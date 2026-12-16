"""Exercise the lifecycle entirely offline. No subprocess may reach simctl."""
from contextlib import redirect_stdout
from io import StringIO
import json
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch
import uuid

import device


class Lifecycle(unittest.TestCase):
    def setUp(self):
        self.udid = str(uuid.uuid4()).upper()
        self.state = "Shutdown"
        self.calls = []
        self.now = 0
        self.devices = []
        temp = tempfile.TemporaryDirectory(dir=Path.cwd())
        self.addCleanup(temp.cleanup)
        self.folder = Path(temp.name) / self.udid / "data/Containers/Data/Application/app/tmp"
        self.folder.mkdir(parents=True)
        self.output = StringIO()

    def simulate(self, cmd, **kw):
        self.assertEqual(cmd[:2], ("xcrun", "simctl"))
        op, *args = cmd[2:]
        self.calls.append(op)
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
        with patch("subprocess.run", self.simulate), redirect_stdout(self.output), \
                patch("time.monotonic", lambda: self.now), patch("time.sleep", self.tick):
            if case == "success":
                device.measure()
            else:
                with self.assertRaises((RuntimeError, ValueError)):
                    device.measure()
        self.assertNotIn("unpublished", self.output.getvalue())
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

if __name__ == "__main__":
    unittest.main()
