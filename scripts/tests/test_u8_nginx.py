"""Exercise the single-event boundary without a daemon or external traffic."""
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import Mock, patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import u8_rehearsal
from u8_fixture import LABEL, project_name
from u8_stack import Stack

LISTEN = b"0: 00000000:0050 00000000:0000 0A\n"
MISS = b"0: 00000000:0050 00000000:0000 01\n1: 0100007F:0050 00000000:0000 0A\n"


def result(stdout, code=0):
    return subprocess.CompletedProcess([], code, stdout, b"private diagnostic")


class NginxEventTests(unittest.TestCase):
    def setUp(self):
        self.now = 100.0
        self.enterContext(patch("time.monotonic", side_effect=lambda: self.now))
        self.enterContext(patch("time.sleep", side_effect=self.advance))
        self.s = s = Stack.__new__(Stack)
        s.report = {}
        s.project = project_name("a" * 16)
        s.ids = {s.name("client"): "client-id"}
        s.nginx_writer = Mock()
        s.execute = Mock(return_value=result(LISTEN))
        s.verify = Mock()
        s.docker = Mock(return_value=result(b"404"))
        s.stop = Mock()

    def advance(self, seconds):
        self.now += seconds

    def record(self):
        record, = self.s.report["nginx_events"]
        self.assertNotIn("private", json.dumps(record))
        self.assertIn("elapsed_ms", record)
        return record

    def test_paths_and_one_transfer_per_stage(self):
        for stage, path in (("legacy", "/fixture/live?omitted=1"),
                            ("target", "/fixture/new?hidden=1"), ("admitted", "/fixture/admitted")):
            s = self.s
            s.nginx_event(stage)
            s.nginx_writer.assert_called_with(stage == "legacy")
            s.verify.assert_called_with("container", s.name("client"), deadline=125)
            args = s.docker.call_args.args
            self.assertEqual(args[:5], ("exec", "-i", "client-id", "curl", "-q"))
            self.assertNotIn("--retry", args)
            self.assertEqual(args[-1], "http://nginx:80" + path)
            self.assertIn("/dev/null", args)
            self.assertEqual(s.report["nginx_events"][-1]["phase"], "complete")
        self.assertEqual((s.docker.call_count, s.stop.call_count, s.execute.call_count), (3, 3, 3))

    def test_delayed_listener_spends_request_budget(self):
        s = self.s
        s.execute.side_effect = [result(MISS), result(LISTEN)]
        s.nginx_event("legacy")
        for call in s.execute.call_args_list:
            self.assertEqual(call.args, ("nginx", "cat", "/proc/net/tcp"))
            self.assertEqual(call.kwargs["deadline"], 125)
        self.assertEqual(self.record()["probes"], 2)
        s.docker.assert_called_once()
        args = s.docker.call_args.args
        self.assertLess(float(args[args.index("--max-time") + 1]), 25)
        self.assertAlmostEqual(s.docker.call_args.kwargs["timeout"], 24.9)

    def test_no_listener(self):
        self.s.execute.return_value = result(MISS)
        with self.assertRaises(TimeoutError):
            self.s.nginx_event("legacy")
        self.s.docker.assert_not_called()
        self.assertTrue(self.record()["timeout"])
        self.assertEqual(self.record()["elapsed_ms"], 25000)
        self.assertIsNone(self.record()["transport_exit"])

    def test_inspection_failure_is_terminal(self):
        self.s.execute.return_value = result(LISTEN, 1)
        with self.assertRaises(ValueError):
            self.s.nginx_event("target")
        self.s.execute.assert_called_once()
        self.s.docker.assert_not_called()
        self.assertEqual(self.record()["phase"], "listener")

    def test_status_and_transport_are_independent(self):
        for raw, code, status in [(b"200", 0, 200), (b"503", 0, 503), (b"404", 18, 404),
                                  (b"000", 7, 0), (b"private body\n404", 0, None)]:
            with self.subTest(raw=raw):
                self.s.report.clear()
                self.s.docker.reset_mock()
                self.s.docker.return_value = result(raw, code)
                with self.assertRaises(ValueError):
                    self.s.nginx_event("target")
                self.s.docker.assert_called_once()
                self.assertEqual(self.record()["status"], status)
                self.assertEqual(self.record()["transport_exit"], code)

    def test_request_timeout(self):
        self.s.docker.side_effect = subprocess.TimeoutExpired(["private"], 25)
        with self.assertRaisesRegex(TimeoutError, "^admitted Nginx request timed out$"):
            self.s.nginx_event("admitted")
        self.s.docker.assert_called_once()
        self.assertTrue(self.record()["timeout"])
        self.assertIsNone(self.record()["status"])

    def test_receipt_persists_through_teardown_error(self):
        s = self.s
        s.prepare = Mock()
        s.stop.side_effect = RuntimeError("stop")
        s.cleanup = Mock(side_effect=RuntimeError("cleanup"))
        with tempfile.TemporaryDirectory() as folder, patch.object(u8_rehearsal, "Stack", return_value=s), \
                patch.object(u8_rehearsal, "legacy", side_effect=lambda stack: stack.nginx_event("legacy")):
            s.directory = Path(folder)
            with self.assertRaisesRegex(RuntimeError, "cleanup"):
                u8_rehearsal.run(None, "baseline")
            data = json.loads((s.directory / "receipt.json").read_bytes())
            self.assertEqual(data, s.report)
            self.assertEqual(self.record()["phase"], "stop")
            self.assertEqual((self.record()["transport_exit"], self.record()["status"]), (0, 404))
            s.cleanup.assert_called_once()

    def test_expired_volume_inspection_blocks_exec(self):
        s = self.s
        del s.verify, s.execute
        s.token = "a" * 16
        s.network = "owned"
        s.allowed_images = {"fixture"}
        info = dict(Name=s.name("client"), Id="client-id", Config=dict(Labels={LABEL: s.token}, Image="fixture"),
                    HostConfig=dict(PortBindings={}, Privileged=False), NetworkSettings=dict(Networks={"owned": {}}),
                    Mounts=[dict(Type="volume", Name=s.volume("logs"))])

        def inspect(*args, **kwargs):
            self.assertEqual(kwargs["timeout"], 1)
            self.advance(1)
            return result(json.dumps([info]).encode())

        s.docker.side_effect = inspect
        with self.assertRaises(TimeoutError):
            s.execute("client", "cat", "/proc/net/tcp", deadline=101)
        s.docker.assert_called_once()

    def test_other_http_callers(self):
        self.s.passwords = {"elastic": "synthetic"}
        self.s.execute.return_value = result(b'{"ready":true}\n200')
        self.assertEqual(self.s.es("/"), {"ready": True})
        self.assertIn("--cacert", self.s.execute.call_args.args)
        self.s.execute.return_value = result(b"refused\n403", 1)
        self.assertEqual(self.s.kb("/", checked=False), (403, "refused"))
        self.assertIn("kbn-xsrf: u8", self.s.execute.call_args.args)
        self.assertEqual(self.s.report, {})


if __name__ == "__main__":
    unittest.main()
