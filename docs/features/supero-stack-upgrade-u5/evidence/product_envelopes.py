"""Inspect an API-generated legacy envelope, an expired push and a malformed version."""
import base64
from datetime import datetime, timedelta, timezone
import json
from test_safety import require_test_target

require_test_target()
from fastapi.testclient import TestClient
from redis import Redis
from app.main import app
from app.tasks import celery_app
from product_matrix import start_worker, stop, trace, wait_for


def main():
    broker = Redis(host="redis", decode_responses=True)
    assert broker.llen("main-queue") == broker.hlen("unacked") == 0
    with TestClient(app) as client:
        response = client.get("/api/v1/task")
    assert response.status_code == 200 and response.json() == {"message": "success"}
    wire = json.loads(broker.lindex("main-queue", 0))
    legacy = wire["headers"]["id"]
    assert wire["content-type"] == "application/json" and wire["headers"]["task"] == "app.tasks.example_task"
    assert json.loads(base64.b64decode(wire["body"]))[0] == ["Hello World"]
    expired = celery_app.send_task("app.tasks.deliver_notification", args=[1, 7],
                                   expires=datetime.now(timezone.utc)-timedelta(seconds=1)).id
    invalid = celery_app.send_task("app.tasks.deliver_notification", args=[2, 7]).id
    worker = start_worker(21882, "envelopes")
    try:
        ids = {legacy, expired, invalid}
        wait_for(lambda: {r["id"] for r in trace() if r["event"] == "ack"}.issuperset(ids),
                 "all direct ACKs", 20)
        events = [r for r in trace() if r["id"] in ids]
        assert any(r["id"] == legacy and r["event"] == "outcome" and
                   r["result"] == "test task returns Hello World" for r in events)
        assert not any(r["id"] == expired and r["event"] == "attempt" for r in events)
        assert any(r["id"] == expired and r["event"] == "revoked" and r["expired"] for r in events)
        assert any(r["id"] == invalid and r["event"] == "outcome" and r["state"] == "FAILURE" for r in events)
        assert broker.llen("main-queue") == broker.hlen("unacked") == broker.zcard("unacked_index") == 0
        return dict(response=response.json(), status=200, queue="main-queue", content_type=wire["content-type"],
                    legacy=legacy, expired=expired, invalid=invalid, events=events, pending=[0,0,0])
    finally:
        stop(worker)


if __name__ == "__main__":
    result = main()
    print("U5_RECEIPT")
    print(json.dumps(result, indent=2))
