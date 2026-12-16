"""Exercise the lifecycle entirely offline. No subprocess may reach simctl."""
from contextlib import redirect_stderr, redirect_stdout
from io import StringIO
import json
from pathlib import Path
import subprocess
import tempfile
import unittest
from types import SimpleNamespace
from unittest.mock import patch
import uuid

import device


class Lifecycle(unittest.TestCase):
    def setUp(self):
        self.udid = str(uuid.uuid4()).upper()
        self.state = "Shutdown"
        self.calls = []
        self.samples = 0
        self.now = 0
        self.devices = []
        temp = tempfile.TemporaryDirectory(dir=Path.cwd())
        self.addCleanup(temp.cleanup)
        self.folder = Path(temp.name) / self.udid / "data/Containers/Data/Application/app/tmp"
        self.folder.mkdir(parents=True)
        self.output = StringIO()

    def simulate(self, cmd, **kw):
        if cmd[0] == "/usr/bin/top":
            self.assertEqual(cmd[1:], ("-l", "2", "-s", "5", "-n", "0"))
            self.assertEqual(kw["env"]["LC_ALL"], "C")
            self.assertTrue(0 < kw["timeout"] <= 10)
            self.samples += 1
            self.tick(5)
            reply = "CPU usage: 100.0% user, 0.0% sys, 0.0% idle\nCPU usage: 50.0% user, 10.0% sys, 40.0% idle "
            return subprocess.CompletedProcess(cmd, 0, stdout=reply.encode())
        if cmd[0] == "/usr/sbin/sysctl":
            self.assertEqual(cmd[1:], ("-n", "kern.memorystatus_vm_pressure_level"))
            self.assertTrue(0 < kw["timeout"] <= 3)
            return subprocess.CompletedProcess(cmd, 0, stdout=b"1\n")
        self.assertEqual(cmd[:2], ("xcrun", "simctl"))
        op, *args = cmd[2:]
        self.calls.append(op)
        if op == "list" and "create" not in self.calls:
            self.assertEqual(kw["timeout"], 5)
        else:
            self.assertEqual(kw["timeout"], {"bootstatus": 240, "install": 420}.get(op, 90))
        if op not in ("create", "list"):
            self.assertEqual(args[0], self.udid)
        if op == self.case:
            raise subprocess.TimeoutExpired(cmd, kw["timeout"], output=b"unpublished")
        reply = ""
        if op == "list":
            reply = json.dumps({"devices": {device.RUNTIME: self.devices}})
        if op == "create":
            self.assertEqual(args[1:], [device.MODEL, device.RUNTIME])
            self.devices = [dict(udid=self.udid, name=args[0], state=self.state,
                                 deviceTypeIdentifier=device.MODEL)]
            if self.case == "foreign":
                self.devices[0]["name"] = "foreign"
            reply = "booted" if self.case == "invalid" else self.udid
        if op == "bootstatus":
            if self.case != "unready":
                self.devices[0]["state"] = "Booted"
            self.now += 60
        if op == "install":
            self.assertEqual(self.devices[0]["state"], "Booted")
        if op == "get_app_container":
            reply = str(self.folder.parent if self.case != "path" else self.folder.parent.parent)
            if self.case == "stale":
                (self.folder / "supero-recover").write_text("ok")
        if op == "launch":
            env = kw["env"]
            phase = env["SIMCTL_CHILD_SUPERO_PHASE"]
            self.assertEqual(env["SIMCTL_CHILD_SUPERO_OWNED"], self.udid)
            self.assertEqual(phase, "seed" if self.calls.count("launch") == 1 else "recover")
            if phase == "recover":
                self.assertEqual(self.calls.count("terminate"), 1)
            pid = 1 if phase == "seed" or self.case == "reused" else 2
            reply = f"{device.BUNDLE}: {pid}"
            if self.case == "premature":
                (self.folder / "supero-recover").write_text("ok")
            if self.case != "missing":
                (self.folder / ("supero-" + phase)).write_text(
                    "failed" if self.case == "failure-" + phase else "ok")
        if op == "shutdown" and self.case != "still-booted":
            self.devices[0]["state"] = "Shutdown"
        if op == "delete" and self.case != "retained":
            self.devices = []
        return subprocess.CompletedProcess(cmd, 0, stdout=reply.encode())

    def tick(self, seconds):
        self.now += seconds

    def exercise(self, case):
        self.case = case
        if case == "existing":
            self.devices = [dict(udid=self.udid)]
        with patch("subprocess.run", self.simulate), redirect_stdout(self.output), redirect_stderr(self.output), \
                patch("os.cpu_count", return_value=3), patch("os.getloadavg", return_value=(4.5, 0, 0)), \
                patch("shutil.disk_usage", return_value=SimpleNamespace(free=16 * 2**30)), \
                patch("time.monotonic", lambda: self.now), patch("time.sleep", self.tick):
            if case == "success":
                device.measure()
            else:
                with self.assertRaises((RuntimeError, ValueError)):
                    device.measure()
        self.assertEqual(self.samples, 3)
        self.assertEqual(self.calls[:4], ["list", "list", "list", "create"])
        self.assertEqual(self.calls.count("create"), 1)
        for private in ("unpublished", self.udid, "foreign", "U9-", device.MODEL, device.RUNTIME):
            self.assertNotIn(private, self.output.getvalue())
        if case in ("invalid", "foreign", "existing"):
            self.assertTrue(set(self.calls) <= {"list", "create"})
        else:
            self.assertEqual(self.calls.count("shutdown"), 1)
            self.assertEqual(self.calls.count("delete"), 1)
        if case in ("boot", "bootstatus", "unready"):
            self.assertNotIn("install", self.calls)
        if case in ("install", "stale", "path"):
            self.assertNotIn("launch", self.calls)
        if case in ("premature", "missing", "failure-seed", "terminate"):
            self.assertEqual(self.calls.count("launch"), 1)
        if case in ("failure-recover", "reused", "success", "shutdown", "delete",
                    "still-booted", "retained"):
            self.assertEqual(self.calls.count("launch"), 2)
        if case == "success":
            self.assertEqual(self.calls.count("terminate"), 2)
            self.assertIn("probe readiness passed 60.00s", self.output.getvalue())
            self.assertIn("probe cleanup passed", self.output.getvalue())
            self.assertFalse(self.devices)


for scenario in ("success", "existing", "invalid", "foreign", "boot", "bootstatus", "unready",
                 "install", "path", "stale", "premature", "missing", "failure-seed", "terminate",
                 "failure-recover", "reused", "shutdown", "delete", "still-booted", "retained"):
    setattr(Lifecycle, "test_" + scenario.replace("-", "_"),
            lambda self, scenario=scenario: self.exercise(scenario))


class Admission(unittest.TestCase):
    def setUp(self):
        self.now = 0
        self.rounds = 0
        self.lists = 0
        self.created = 0
        self.output = StringIO()
        self.last = str(uuid.uuid4()).upper()

    def command(self, cmd, **kw):
        timeout = kw["timeout"]
        self.assertGreater(timeout, 0)
        if cmd[0] == "/usr/bin/top":
            self.rounds += 1
            if self.case == "missing":
                raise FileNotFoundError("private")
            if self.case == "timeout":
                raise subprocess.TimeoutExpired(cmd, timeout, output=b"private")
            self.now += {"short": 4, "late": 10, "deadline": 6}.get(self.case, 5)
            idle = 39 if self.case == "busy" or (self.case == "transient" and self.rounds == 3) else 40
            reply = "CPU usage: 50.0% user, 10.0% sys, 40.0% idle\n"
            if self.case != "single":
                reply += f"CPU usage: {90-idle}.0% user, 10.0% sys, {idle}.0% idle"
            if self.case == "malformed":
                reply = reply.replace("40.0% idle", "99.0% idle")
            if self.case == "bad-first":
                reply = reply.replace("50.0%", "private", 1)
            if self.case == "padded":
                reply = reply.replace("40.0%", "40.00%")
            if self.case == "range":
                reply = reply.replace("40.0%", "100.1%")
            if self.case == "decode":
                return subprocess.CompletedProcess(cmd, 0, stdout=b"private\xff")
            if self.case == "cpu-exit":
                return subprocess.CompletedProcess(cmd, 1, stdout=b"private")
            if self.case == "edge":
                reply = reply.replace("50.0% user, 10.0% sys, 40.0% idle",
                                      "50.1% user, 10.0% sys, 39.99% idle")
        elif cmd[0] == "/usr/sbin/sysctl":
            self.now += 3 if self.case == "late-pressure" else 0
            reply = {"warning": "2", "critical": "4", "unknown": "8", "empty": ""}.get(self.case, "1")
            if self.case == "error":
                return subprocess.CompletedProcess(cmd, 1, stdout=b"private")
        elif cmd[2] == "create":
            self.created += 1
            # Stop at creation. Full successful admission runs in Lifecycle.
            raise RuntimeError("reached create")
        else:
            self.assertEqual(cmd, ("xcrun", "simctl", "list", "devices", "--json"))
            self.lists += 1
            self.assertLessEqual(timeout, 5)
            if self.case == "list-timeout":
                raise subprocess.TimeoutExpired(cmd, timeout, output=b"private")
            if self.case == "slow-list":
                self.now += 5.01
            if self.case == "final-deadline" and self.lists == 3:
                self.assertEqual(timeout, 1)
                self.now += 1
            row = dict(udid=self.last, name="private")
            rows = [row, row] if self.case == "duplicate" else [row]
            reply = json.dumps({"devices": {device.RUNTIME: rows}})
            if self.case == "duplicate-field":
                reply = '{"devices": {}, ' + reply[1:]
            if self.case == "bad-list":
                reply = "private"
            if self.case == "runtime":
                reply = '{"devices": {}}'
            if self.case == "shape":
                reply = json.dumps({"devices": {device.RUNTIME: {}}})
        return subprocess.CompletedProcess(cmd, 0, stdout=reply.encode())

    def space(self, path):
        if self.case == "final-deadline" and self.rounds == 3 and path == ".":
            self.now = 179
        low = self.case == ("workspace" if path == "." else "home")
        return SimpleNamespace(free=16 * 2**30 - int(low))

    def exercise(self, case):
        self.case = case
        load = {"load": 4.51, "nan": float("nan"), "deadline": 20}.get(case, 4.5)
        with patch("subprocess.run", self.command), redirect_stdout(self.output), redirect_stderr(self.output), \
                patch("time.monotonic", lambda: self.now), patch("shutil.disk_usage", self.space), \
                patch("os.cpu_count", return_value=None if case == "cpus" else 3), \
                patch("os.getloadavg", return_value=(load, 0, 0)):
            with self.assertRaises((RuntimeError, ValueError, FileNotFoundError)):
                device.measure()
        log = self.output.getvalue()
        self.assertNotIn("private", log)
        self.assertNotIn(self.last, log)
        failures = {"bad-first": "format", "padded": "format", "single": "interval-count",
                    "range": "range", "malformed": "total", "decode": "decode",
                    "cpu-exit": "command", "missing": "command", "timeout": "timeout",
                    "short": "timing", "late": "timing", "deadline": "timing",
                    "cpus": "capacity", "nan": "capacity"}
        diagnostics = [line for line in log.splitlines() if line.startswith("cpu failure ")]
        self.assertEqual(diagnostics, ["cpu failure " + failures[case]] if case in failures else [])
        self.assertNotIn("CPU usage", log)
        if case == "transient":
            self.assertEqual((self.rounds, self.lists, self.created), (6, 5, 1))
            self.assertEqual([json.loads(x[7:])["streak"] for x in log.splitlines()
                              if x.startswith("health ")], [1, 2, 0, 1, 2, 3])
            self.assertIn("probe admission passed", log)
            self.assertEqual([json.loads(x[7:])["idle_pct"] for x in log.splitlines()
                              if x.startswith("health ")], [40, 40, 39, 40, 40, 40])
        else:
            self.assertEqual(self.created, 0)
            self.assertIn("probe admission failed", log)
            if case in ("busy", "edge", "load", "warning", "critical", "workspace", "home", "deadline"):
                self.assertEqual((self.rounds, self.lists), (30, 0))
            elif case == "final-deadline":
                self.assertEqual((self.rounds, self.lists, self.now), (3, 3, 180))
            else:
                self.assertEqual(self.rounds, 1)
                self.assertEqual(self.lists, int(case in ("list-timeout", "slow-list", "bad-list",
                                                         "duplicate", "duplicate-field", "runtime", "shape")))


for scenario in ("bad-first", "padded", "range", "decode", "cpu-exit", "edge",
                 "busy", "transient", "load", "warning", "critical", "workspace", "home", "deadline",
                 "short", "late", "late-pressure", "single", "malformed", "unknown", "empty", "missing",
                 "timeout", "error", "cpus", "nan", "list-timeout", "slow-list", "bad-list", "runtime",
                 "duplicate", "duplicate-field", "shape", "final-deadline"):
    setattr(Admission, "test_" + scenario.replace("-", "_"),
            lambda self, scenario=scenario: self.exercise(scenario))


class Aggregate(unittest.TestCase):
    first = "CPU usage: 100.0% user, 0.0% sys, 0.0% idle\n"

    def decode(self, user, system, idle):
        return device.cpu_idle(self.first + f"CPU usage: {user}% user, {system}% sys, {idle}% idle ")

    def test_local_intervals(self):
        self.assertEqual(self.decode("6.46", "3.45", "90.7"), 9007)
        self.assertEqual(self.decode("5.2", "2.48", "92.49"), 9249)

    def test_tick_sweeps(self):
        for total in (1500, 1600, 1800):
            def encode(ticks):
                whole, remainder = divmod(100 * ticks, total)
                return f"{whole}.{100 * remainder // total}"

            for idle in range(total + 1):
                user = (total - idle) // 2
                observed = self.decode(encode(user), encode(total - idle - user), encode(idle))
                self.assertEqual(observed, idle * 10000 // total, (total, idle))

    def test_boundaries(self):
        self.assertEqual(self.decode("50.1", "10.0", "39.99"), 3999)
        self.assertEqual(self.decode("49.98", "10.0", "40.0"), 4000)
        self.assertEqual(self.decode("0.0", "0.0", "100.0"), 10000)
        for user in ("49.97", "50.1"):
            with self.assertRaisesRegex(device.InvalidCPU, "total"):
                self.decode(user, "10.0", "40.0")

    def test_no_format_fallback(self):
        for value in ("40", "040.0", "40.00", "40.01", "40.000", "+40.0", "-40.0",
                      "40e0", "40.", "NaN", "４０.0", "40.0%", ""):
            with self.subTest(value=value), self.assertRaisesRegex(device.InvalidCPU, "format"):
                self.decode("50.0", "10.0", value)
        # Ordinary decimal interpretation alone would make this total 100%.
        with self.assertRaisesRegex(device.InvalidCPU, "total"):
            self.decode("49.5", "10.0", "40.5")
        for data in ("", self.first, self.first * 3):
            with self.assertRaisesRegex(device.InvalidCPU, "interval-count"):
                device.cpu_idle(data)


if __name__ == "__main__":
    unittest.main()
