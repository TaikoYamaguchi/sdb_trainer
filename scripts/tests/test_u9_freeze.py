"""Reject substitutions before contacting a registry."""
import hashlib
import json
from pathlib import Path
import shutil
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import u0_baseline as baseline
import u9_freeze as freeze


class InventoryTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        root = Path(temporary.name)
        (root / "backend").mkdir()
        for name in baseline.BUILD_INPUTS:
            shutil.copyfile(freeze.ROOT / "backend" / name, root / "backend" / name)
        (root / "scripts").mkdir()
        shutil.copyfile(freeze.ROOT / "scripts/u0_baseline.py", root / "scripts/u0_baseline.py")
        self.receipt = root / "uvicorn-dec16/python-freeze.json"
        self.receipt.parent.mkdir()
        shutil.copyfile(freeze.DOC / "uvicorn-dec16/python-freeze.json", self.receipt)
        self.enterContext(patch.multiple(freeze, ROOT=root, DOC=root))

    def test_current(self):
        baseline.verify_build_inputs(freeze.ROOT / "backend")
        packages, source = freeze.deployed_python()
        self.assertEqual(source["sha256"], freeze.PYTHON_RECEIPT_SHA256)
        self.assertEqual(len(packages), 104)
        for pin in (freeze.ROOT / "backend/requirements.txt").read_text().splitlines():
            name, version = pin.split("==")
            self.assertEqual(packages[freeze.canonical(name)], version)

    def refused(self):
        with patch.object(freeze, "fetch") as remote, patch.object(freeze, "yaml") as parse:
            with self.assertRaises((ValueError, FileNotFoundError)):
                freeze.main()
            parse.assert_not_called()
            remote.assert_not_called()

    def test_substitution(self):
        snapshot = json.loads(self.receipt.read_bytes())
        for field, value in [("image_id", "sha256:" + "1" * 64), ("revision", "0" * 40),
                             ("packages", snapshot["packages"][:-1]),
                             ("distributions", snapshot["distributions"] * 2)]:
            with self.subTest(field=field):
                self.receipt.write_text(json.dumps({**snapshot, field: value}))
                self.refused()
        self.receipt.unlink()
        self.refused()

    def test_changed_inputs(self):
        for name in baseline.BUILD_INPUTS:
            path = freeze.ROOT / "backend" / name
            raw = path.read_bytes()
            path.write_bytes(raw + b"\n")
            self.refused()
            with self.assertRaises(RuntimeError):
                baseline.verify_build_inputs(path.parent)
            path.write_bytes(raw)

    def test_only_reviewed_stages_can_build(self):
        path = freeze.ROOT / "backend/Dockerfile"
        recipe = path.read_text()
        replacement = "python:3.15.3@sha256:" + "0" * 64
        # The two stages share a base. Substitute only one FROM at a time.
        builder = f"FROM {baseline.BUILDER_IMAGE} AS builder"
        runtime = f"FROM {baseline.PYTHON_IMAGE}\n"
        for stage, altered in (
            ("builder", recipe.replace(builder, f"FROM {replacement} AS builder")),
            ("runtime", recipe.replace(runtime, f"FROM {replacement}\n")),
            ("extra", recipe + f"FROM {replacement}\n"),
        ):
            with self.subTest(stage=stage):
                self.assertNotEqual(altered, recipe)
                path.write_text(altered)
                with self.assertRaises(RuntimeError):
                    baseline.verify_build_inputs(path.parent)
                self.refused()

    def test_stale_runner(self):
        runner = freeze.ROOT / "scripts/u0_baseline.py"
        original = runner.read_bytes()
        changed = original.replace(baseline.BUILDER_IMAGE.encode(), b"python:3.15.2", 1)
        self.assertNotEqual(original, changed)
        runner.write_bytes(changed)
        self.refused()

    def test_new_digest_does_not_bypass_pin_validation(self):
        snapshot = json.loads(self.receipt.read_bytes())
        for record in snapshot["distributions"]:
            if record["name"].lower() == "redis":
                record["version"] = "8.2.0"
        snapshot["packages"] = [pin.replace("redis==8.2.1", "redis==8.2.0") for pin in snapshot["packages"]]
        self.receipt.write_text(json.dumps(snapshot))
        digest = hashlib.sha256(self.receipt.read_bytes()).hexdigest()
        with patch.object(freeze, "PYTHON_RECEIPT_SHA256", digest):
            self.refused()


if __name__ == "__main__":
    unittest.main()
