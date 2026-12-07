"""No network, DB library or pytest import. Check the test transport before collection."""
import json
import os
from pathlib import Path
import sys
from unittest.mock import Mock

ROOT = Path(__file__).resolve().parents[4]
sys.path.insert(0, str(ROOT / "backend"))
identity = "0192abcdef34"
dsn = f"postgresql://supero_test:synthetic_only@supero-test-db-{identity}:5432/supero_upgrade_test_{identity}"
os.environ.update(SUPERO_TEST_MODE="1", SUPERO_TEST_RUN_ID=identity, DATABASE_URL=dsn)
from app.core.firebase import post_message

requests = Mock()
sys.modules["requests"] = requests
url = "http://127.0.0.1:2048/v1/projects/u5/messages:send"
cases = [(dsn, url.replace("127.0.0.1", "outside.invalid"), "synthetic"),
         (dsn, url, "different"), (dsn, url.replace(":2048", ":80"), "synthetic"),
         (dsn, url + "?target=outside.invalid", "synthetic"),
         (dsn, url.replace("127.0.0.1", "127.0.0.1@outside.invalid"), "synthetic"),
         ("postgresql://invalid.invalid/unauthorized", url, "synthetic")]
for candidate, origin, bearer in cases:
    os.environ["DATABASE_URL"] = candidate
    try:
        post_message(origin, bearer, {})
    except RuntimeError as exc:
        assert "G0:" in str(exc)
    else:
        raise AssertionError("Test transport accepted forbidden target")
assert not requests.mock_calls
print(json.dumps(dict(cases=len(cases), transport_calls=0)))
