"""Executed inside the inspected U9 backend container, with generated test CAs."""
import hashlib
import json
import os
from pathlib import Path
import re
import secrets
import threading
import time

import requests
from sqlalchemy import text
from test_safety import require_test_target

require_test_target()
from app.core.celery_app import celery_app
from app.db.session import engine

http = requests.Session()
http.trust_env = False
api_ca = Path("/tmp/u9-api-ca.crt")
api_ca.write_text(os.environ["U9_API_CA"])
http.verify = str(api_ca)
payload = secrets.token_bytes(64)
reply = http.post("https://nginx/api/temp/videos", files={"file": ("u9.mp4", payload, "video/mp4")}, timeout=15)
reply.raise_for_status()
row = reply.json()
name = Path(row["video"]).name
assert re.fullmatch(r"[0-9a-f-]{36}\.mp4", name)
with engine.connect() as connection:
    assert connection.scalar(text('SELECT video FROM "temporaryVideo" WHERE id=:id'), {"id": row["id"]}) == row["video"]
path = "/api/videos/" + name
read = http.get("https://nginx" + path, timeout=15)
assert read.status_code == 200 and read.content == payload

ready, received, succeeded = threading.Event(), set(), {}
def observe():
    with celery_app.connection() as connection:
        def event(data):
            if data["type"] == "worker-heartbeat":
                ready.set()
            if data["type"] == "task-received" and data["name"] == "app.tasks.example_task":
                received.add(data["uuid"])
            if data["type"] == "task-succeeded" and data["uuid"] in received:
                succeeded[data["uuid"]] = data.get("result")
                receiver.should_stop = True
        receiver = celery_app.events.Receiver(connection, handlers={"*": event})
        receiver.capture(timeout=12, wakeup=True)

celery_app.control.enable_events()
observer = threading.Thread(target=observe, daemon=True)
observer.start()
assert ready.wait(15), "no worker heartbeat observed"
task = http.get("https://nginx/api/v1/task", timeout=15)
assert task.status_code == 200 and task.json() == {"message": "success"}
observer.join(15)
assert len(succeeded) == 1 and "test task returns Hello World" in str(next(iter(succeeded.values())))

elk_ca = Path("/tmp/u9-elk-ca.crt")
elk_ca.write_text(os.environ["U9_ELK_CA"])
http.verify = str(elk_ca)
http.auth = ("supero_reader", os.environ["U9_READER"])
http.headers["kbn-xsrf"] = "u9"
view = http.get("https://kibana:5601/api/data_views/data_view/u8-nginx", timeout=15)
view.raise_for_status()
pattern = view.json()["data_view"]["title"]
assert pattern == "nginx-logs-*"
query = {"params": {"index": pattern, "body": {"size": 4, "query": {"match_phrase": {"url.original": path}}}},
         "legacyHitsTotal": False}
deadline = time.monotonic() + 90
while True:
    result = http.post("https://kibana:5601/internal/search/es", json=query, timeout=15,
                       headers={"x-elastic-internal-origin": "Kibana", "elastic-api-version": "1"})
    result.raise_for_status()
    hits = result.json()["rawResponse"]["hits"]["hits"]
    if hits:
        break
    assert time.monotonic() < deadline, "request missing from restored Kibana view"
    time.sleep(1)
assert len(hits) == 1 and hits[0]["_source"]["url"]["original"] == path
print(json.dumps({"observer": "backend", "stored_row": row["id"], "sha256": hashlib.sha256(payload).hexdigest(),
                  "api_read": read.status_code, "worker_task": next(iter(succeeded)),
                  "worker_result": next(iter(succeeded.values())), "kibana_count": len(hits),
                  "kibana_index": hits[0]["_index"], "request_id": hits[0]["_id"]}))
