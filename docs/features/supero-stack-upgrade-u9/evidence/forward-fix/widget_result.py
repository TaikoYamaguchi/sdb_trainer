"""Require the named discard behavior, including the observed wrong writes on the control."""
from hashlib import sha256
import json
from pathlib import Path
import sys

revision, exit_code, filename = sys.argv[1:]
affected = revision == "af95d62016af1c6c4df9568e9d65cbd55b4bab74"
assert affected or revision == "c9d43ad86ab872b4d5ca0bb048e6c5a442263d24"
raw = Path(filename).read_bytes()
cases = {}
prefix = "workout discard dialog: "
unexpected = []
finished = []
for line in raw.splitlines():
    if not line.startswith(b"{"):
        continue
    event = json.loads(line)
    kind = event.get("type")
    if kind == "testStart" and event["test"]["name"].startswith(prefix):
        case = event["test"]
        cases[case["id"]] = {"name": case["name"][len(prefix):], "observed": []}
    target = cases.get(event.get("testID"))
    if kind == "print" and event.get("message", "").startswith("U9_DISCARD") and target:
        target["observed"].append(event["message"])
    if kind == "testDone" and target:
        assert not event["skipped"] and not event["hidden"]
        target["result"] = event["result"]
    if kind == "error" and (not affected or not target or target["name"] != "confirmAfterRemoval"):
        unexpected.append(event.get("error"))
    if kind == "done":
        finished.append(event["success"])
expected = {"confirm": ("[0]", 1), "dismiss": ("[]", 0),
            "confirmAfterRemoval": ("[0]", 1) if affected else ("[]", 0)}
print("U9_WIDGET", revision, "exit", exit_code, "sha256", sha256(raw).hexdigest(), list(cases.values()), flush=True)
if unexpected:
    raise SystemExit(f"Unexpected Flutter failure: {unexpected}")
assert len(cases) == 3 and {case["name"] for case in cases.values()} == set(expected)
for case in cases.values():
    name = case["name"]
    rows, filters = expected[name]
    assert case["observed"] == [f"U9_DISCARD {name} restored={rows} filters={filters}"]
    assert case["result"] == ("error" if affected and name == "confirmAfterRemoval" else "success") or (
        affected and name == "confirmAfterRemoval" and case["result"] == "failure")
assert finished == [not affected] and int(exit_code) == (1 if affected else 0)
