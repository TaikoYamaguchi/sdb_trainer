"""Runs inside the isolated package-only Python container."""
import importlib.metadata
import json
import os
import platform
import signal
import subprocess
import sys
import time
from pathlib import Path

from redis import Redis

from app.core.celery_app import celery_app


def wait_for(check, label, timeout=45):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        if check():
            return
        time.sleep(0.2)
    raise RuntimeError(f"Timed out waiting for {label}")


def start_worker(log):
    return subprocess.Popen(
        [sys.executable, "-m", "celery", "-A", "app.tasks:celery_app", "worker",
         "-I", "probe_task", "--pool=solo", "-Q", "main-queue", "--loglevel=INFO",
         "--without-gossip", "--without-mingle", "--without-heartbeat"],
        stdout=log, stderr=subprocess.STDOUT, start_new_session=True,
    )


def stop(worker):
    if worker.poll() is None:
        os.killpg(worker.pid, signal.SIGKILL)
    worker.wait(timeout=10)


def main():
    redis = Redis(host="redis", decode_responses=True)
    redis.ping()
    assert redis.dbsize() == 0
    versions = {p: importlib.metadata.version(p) for p in ("celery", "redis", "kombu")}
    log_path = Path("/tmp/u5-worker.log")
    cases = []
    with log_path.open("wb") as log:
        legacy = celery_app.send_task("app.tasks.example_task", args=["Hello World"])
        assert redis.llen("main-queue") == 1
        envelope = json.loads(redis.lindex("main-queue", 0))
        worker = start_worker(log)
        try:
            expected = f"app.tasks.example_task[{legacy.id}] succeeded"
            wait_for(lambda: expected in log_path.read_text() and
                     "test task returns Hello World" in log_path.read_text() and
                     redis.hlen("unacked") == 0, "legacy result and ack")
            for accepted in (False, True):
                for policy in ("suppress", "retry"):
                    event = f"{accepted}-{policy}"
                    redis.set(f"provider:accept:{event}", "yes" if accepted else "no")
                    job = celery_app.send_task("app.tasks.u5_probe", args=[event, policy])
                    wait_for(lambda: redis.get(f"observer:barrier:{event}") == job.id,
                             "provider boundary")
                    assert redis.hlen("unacked") == 1
                    stop(worker)
                    state = redis.get(f"attempt:{event}")
                    assert state == "uncertain"
                    time.sleep(3)  # Exceed the probe worker's two-second visibility timeout.
                    worker = start_worker(log)
                    wait_for(lambda: redis.get(f"observer:redelivery:{event}") == "True"
                             and redis.hlen("unacked") == 0, "redelivery and ack")
                    effects = int(redis.get(f"provider:effects:{event}") or 0)
                    assert effects == int(accepted) + int(policy == "retry")
                    cases.append(dict(accepted_before_kill=accepted, recovery=policy,
                                      sender_state=state, unacked_at_kill=1, redelivered=True,
                                      unacked_after=0, observed_effects=effects))
        finally:
            stop(worker)
    print(json.dumps(dict(python=platform.python_version(), arch=platform.machine(),
                          redis_server=redis.info("server")["redis_version"],
                          packages=versions, queue="main-queue",
                          serializer=envelope["content-type"], legacy_task_id=legacy.id,
                          legacy_result="test task returns Hello World", cases=cases)))


if __name__ == "__main__":
    main()
