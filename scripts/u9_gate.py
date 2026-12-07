"""Fail the integration check until every required observation has a reviewed pass."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
FEATURE = "docs/features/supero-stack-upgrade-u9/"
DOC = ROOT / FEATURE
CASES = {
    "G0": ("preconnection", "positive-binds"),
    "G1": ("resolution", "all-latest", "native-freeze"),
    "G2": ("backend-suite", "api-wire-contract"),
    "G3": ("flutter-suite", "analyzer", "android-release", "ios-simulator", "ios-signed-archive"),
    "G4": ("android-old-new", "ios-old-new", "real-oauth", "real-push", "clear-logout-retry",
           "feed-uncertainty", "timer-retry", "identity-assurance"),
    "G5": ("synthetic-restore", "post-write-reconciliation", "representative-recovery"),
    "G6": ("worker-acceptances", "worker-crash-drain", "proxy-db-restart", "elk-restore-replay",
           "joined-startup", "joined-client"),
    "G7": ("representative-load", "advisories", "old-client-backout", "operational-checklist"),
    "auxiliary": ("usage-and-qualification",),
}
REQUIRED = {f"{group}/{case}" for group, cases in CASES.items() for case in cases}


def digest(data):
    return hashlib.sha256(data).hexdigest()


def candidate():
    # Git metadata only, including file mode/path. Task reports have their own content hashes.
    entries = subprocess.check_output(["git", "ls-tree", "-rz", "--full-tree", "HEAD"], cwd=ROOT)
    return digest(b"".join(e + b"\0" for e in entries.split(b"\0") if e and
                           not e.split(b"\t", 1)[1].startswith(FEATURE.encode())))


def confirms_members(oracles, members, receipts):
    """Compare each reviewed observation with the actual value in a hashed JSON receipt."""
    if not isinstance(oracles, dict) or set(oracles) != set(members):
        return False
    for checks in oracles.values():
        if not isinstance(checks, list) or not checks:
            return False
        for check in checks:
            if not isinstance(check, dict) or set(check) != {"file", "keys", "equals"}:
                return False
            keys = check["keys"]
            if not isinstance(keys, list) or not keys:
                return False
            try:
                value = receipts[check["file"]]
                for key in keys:
                    if isinstance(value, list):
                        if type(key) is not int or key < 0:
                            return False
                    elif not isinstance(value, dict) or not isinstance(key, str):
                        return False
                    value = value[key]
            except (KeyError, IndexError, TypeError):
                return False
            # JSON distinguishes false from zero and true from one.
            if json.dumps(value, sort_keys=True) != json.dumps(check["equals"], sort_keys=True):
                return False
    return True


def validate(matrix, review, fingerprint, doc=DOC):
    errors = []
    if matrix.get("candidate") != fingerprint:
        errors.append("candidate changed")
    cases = matrix.get("cases", {})
    if set(cases) != REQUIRED:
        errors.append("required case inventory differs")
    if review.get("matrix_sha256") != digest(json.dumps(matrix, sort_keys=True, separators=(",", ":")).encode()):
        errors.append("independent review does not cover this matrix")
    if (not matrix.get("author_session") or not review.get("reviewer_session") or review.get("reviewer_session") == matrix.get("author_session")
            or review.get("candidate") != fingerprint or review.get("verdict") != "approved"
            or set(review.get("approved_cases", [])) != REQUIRED):
        errors.append("independent qualification pending")
    for case in sorted(REQUIRED):
        row = cases.get(case, {})
        status = row.get("status", "MISSING")
        if status != "PASS":
            errors.append(f"{case} {status}")
            continue
        counts = row.get("counts", {})
        keys = {"expected", "executed", "passed", "skipped", "failed"}
        if (set(counts) != keys or any(type(n) is not int or n < 0 for n in counts.values())
                or counts["expected"] < 1 or not counts["expected"] == counts["executed"] == counts["passed"]
                or counts["skipped"] or counts["failed"]):
            errors.append(f"{case} incomplete execution counts")
        actual = row.get("executed_ids", [])
        expected = review.get("required_ids", {}).get(case, [])
        if (not isinstance(actual, list) or not all(isinstance(i, str) and i.strip() for i in actual)
                or len(actual) != len(set(actual)) or len(actual) != counts.get("executed")
                or not isinstance(expected, list) or sorted(expected) != sorted(actual)):
            errors.append(f"{case} required observations lack independent confirmation")
        refs = row.get("evidence", {})
        if not refs:
            errors.append(f"{case} missing evidence")
        receipts = {}
        for path, sha in refs.items():
            target = doc / path
            if (not path.startswith("evidence/") or not target.resolve().is_relative_to(doc / "evidence")
                    or target.resolve() != target or not target.is_file() or digest(target.read_bytes()) != sha):
                errors.append(f"{case} missing or changed evidence {path}")
            elif target.suffix == ".json":
                try:
                    receipts[path] = json.loads(target.read_bytes())
                except (ValueError, UnicodeError):
                    errors.append(f"{case} invalid JSON receipt {path}")
        oracles = review.get("member_oracles", {}).get(case)
        if not confirms_members(oracles, actual, receipts):
            errors.append(f"{case} observed member results differ from independent expectations")
    return errors


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--fingerprint", action="store_true")
    args = parser.parse_args()
    if args.fingerprint:
        print(candidate())
        return 0
    matrix = json.loads((DOC / "qualification.json").read_bytes())
    review_path = DOC / "qualification-review.json"
    review = json.loads(review_path.read_bytes()) if review_path.is_file() else {}
    errors = validate(matrix, review, candidate())
    if errors:
        print("U9 qualification withheld")
        print("\n".join(errors))
        return 1
    print(f"All {len(REQUIRED)} U9 qualification records passed independent review")
    return 0


if __name__ == "__main__":
    sys.exit(main())
