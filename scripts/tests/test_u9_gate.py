"""Exercise the integration check with fabricated counts, evidence and review identities."""
from copy import deepcopy
import hashlib
import json
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import u9_gate as gate


class QualificationTest(unittest.TestCase):
    def setUp(self):
        self.scratch = tempfile.TemporaryDirectory()
        self.addCleanup(self.scratch.cleanup)
        self.doc = Path(self.scratch.name).resolve()
        (self.doc / "evidence").mkdir()
        proof = self.doc / "evidence/fixture.json"
        proof.write_text(json.dumps({"members": {"first": "PASS", "second": "PASS"}}))
        self.fingerprint = "a" * 64
        row = {"status": "PASS", "executed_ids": ["first", "second"], "counts": dict(expected=2, executed=2, passed=2, skipped=0, failed=0),
               "evidence": {"evidence/fixture.json": hashlib.sha256(proof.read_bytes()).hexdigest()}}
        self.matrix = {"candidate": self.fingerprint, "author_session": "author",
                       "cases": {key: deepcopy(row) for key in gate.REQUIRED}}

    def review(self):
        return {"matrix_sha256": gate.digest(json.dumps(self.matrix, sort_keys=True, separators=(",", ":")).encode()),
                "reviewer_session": "reviewer", "candidate": self.fingerprint, "verdict": "approved",
                "approved_cases": sorted(gate.REQUIRED),
                "member_oracles": {key: {member: [
                    {"file": "evidence/fixture.json", "keys": ["members", member], "equals": "PASS"}
                ] for member in ("first", "second")} for key in gate.REQUIRED},
                "required_ids": {key: ["first", "second"] for key in gate.REQUIRED}}

    def issues(self, review=None):
        return gate.validate(self.matrix, self.review() if review is None else review, self.fingerprint, self.doc)

    def test_complete_synthetic_evidence(self):
        self.assertEqual(self.issues(), [])

    def test_absent_case(self):
        del self.matrix["cases"]["G4/real-oauth"]
        self.assertIn("required case inventory differs", self.issues())

    def test_unsupported_pass(self):
        self.assertIn("independent qualification pending", self.issues({}))
        review = self.review()
        review["reviewer_session"] = "author"
        self.assertIn("independent qualification pending", self.issues(review))

    def test_stale_candidate_or_review(self):
        initial = self.review()
        self.matrix["candidate"] = "b" * 64
        failures = self.issues(initial)
        self.assertIn("candidate changed", failures)
        self.assertIn("independent review does not cover this matrix", failures)

    def test_skipped_or_empty(self):
        for count in (dict(expected=2, executed=1, passed=1, skipped=1, failed=0),
                      dict(expected=0, executed=0, passed=0, skipped=0, failed=0)):
            self.matrix["cases"]["G2/backend-suite"]["counts"] = count
            self.assertIn("G2/backend-suite incomplete execution counts", self.issues())

    def test_independent_inventory_rejects_replacement_or_deleted_case(self):
        expected = self.review()
        row = self.matrix["cases"]["G2/backend-suite"]
        row["executed_ids"] = ["first", "substitute"]
        self.assertIn("G2/backend-suite required observations lack independent confirmation", self.issues(expected))
        row["executed_ids"] = ["first"]
        row["counts"].update(expected=1, passed=1, executed=1)
        self.assertIn("G2/backend-suite required observations lack independent confirmation", self.issues(expected))

    def test_missing_author(self):
        del self.matrix["author_session"]
        self.assertIn("independent qualification pending", self.issues())

    def test_changed_evidence(self):
        (self.doc / "evidence/fixture.json").write_text("changed receipt")
        self.assertTrue(any("missing or changed evidence" in e for e in self.issues()))

    def test_observed_outcome_overrules_a_passing_matrix(self):
        case = "G2/backend-suite"
        for wrong in ("FAIL", "SKIP", None):
            with self.subTest(wrong=wrong):
                members = {"first": "PASS"}
                if wrong is not None:
                    members["second"] = wrong
                path = "evidence/fixture.json"
                raw = json.dumps({"members": members}).encode()
                (self.doc / path).write_bytes(raw)
                self.matrix["cases"][case]["evidence"][path] = gate.digest(raw)
                self.assertIn(f"{case} observed member results differ from independent expectations", self.issues())

    def test_unbound_oracle_and_missing_oracle(self):
        review = self.review()
        case = "G4/real-push"
        review["member_oracles"][case]["first"][0]["file"] = "evidence/other.json"
        del review["member_oracles"]["G2/backend-suite"]["second"]
        errors = self.issues(review)
        for case in ("G4/real-push", "G2/backend-suite"):
            self.assertIn(f"{case} observed member results differ from independent expectations", errors)

    def test_blocked_case(self):
        self.matrix["cases"]["G5/representative-recovery"]["status"] = "BLOCKED"
        self.assertIn("G5/representative-recovery BLOCKED", self.issues())


if __name__ == "__main__":
    unittest.main()
