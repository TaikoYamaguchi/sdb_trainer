"""Feed to Python inside the guarded U1 runner after a successful baseline run."""
import base64
import json
import os
import subprocess
import sys
import time
from tempfile import TemporaryFile

from test_safety import require_test_target

require_test_target()
from fastapi.testclient import TestClient
from redis import Redis
from app.main import app

redis = Redis(host="redis", decode_responses=True)
assert redis.llen("main-queue") == redis.hlen("unacked") == 0
with TestClient(app) as client:
    response = client.get("/api/v1/task")
assert response.status_code == 200 and response.json() == {"message": "success"}
assert redis.llen("main-queue") == 1
envelope = json.loads(redis.lindex("main-queue", 0))
task = envelope["headers"]["task"]
task_id = envelope["headers"]["id"]
args = json.loads(base64.b64decode(envelope["body"]))[0]
assert task == "app.tasks.example_task" and args == ["Hello World"]
assert envelope["content-type"] == "application/json"
with TemporaryFile() as log:
    worker = subprocess.Popen(
        [sys.executable, "-m", "celery", "--app", "app.tasks", "worker", "--loglevel=INFO",
         "-Q", "main-queue", "-c", "1"], stdout=log, stderr=subprocess.STDOUT,
    )
    try:
        deadline = time.monotonic() + 30
        while time.monotonic() < deadline:
            output = os.pread(log.fileno(), 1024 * 1024, 0).decode(errors="replace")
            if (f"{task}[{task_id}] succeeded" in output
                    and "test task returns Hello World" in output
                    and redis.llen("main-queue") == redis.hlen("unacked") == 0):
                break
            if worker.poll() is not None:
                raise RuntimeError("Worker exited before the task completed")
            time.sleep(0.2)
        else:
            raise RuntimeError("Timed out waiting for the worker result and ack")
    finally:
        if worker.poll() is None:
            worker.terminate()
        worker.wait(timeout=20)
print(json.dumps(dict(status=response.status_code, response=response.json(), task=task, id=task_id,
                      args=args, queue="main-queue", serializer=envelope["content-type"],
                      redis_server=redis.info("server")["redis_version"], pending=0, unacked=0,
                      worker_result="test task returns Hello World")))
