"""Execute one stage inside a sealed worker image. The host sequences the three brokers."""
import hashlib
import importlib.metadata
import json
import os
import signal
import platform
import subprocess
import sys
import time
from datetime import datetime, timedelta, timezone
from pathlib import Path

from redis import Redis

from app.tasks import celery_app

QUEUE = "main-queue"
EXAMPLE = "app.tasks.example_task"
FIXTURE = "app.tasks.broker_fixture"
TRACE = Path("/tmp/broker-trace.jsonl")
LOG = Path("/tmp/worker.log")
ENVELOPE = Path("/tmp/held-envelope.json")
broker = Redis(host="redis", decode_responses=True, socket_connect_timeout=2, socket_timeout=3)


def wait(check, label, timeout=45):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        value = check()
        if value:
            return value
        time.sleep(0.1)
    raise RuntimeError(f"timeout: {label}; worker tail: {LOG.read_text()[-1800:]}")


def events(task_id, event=None):
    if not TRACE.exists():
        return []
    lines = TRACE.read_bytes().split(b"\n")[:-1]
    rows = (json.loads(line) for line in lines)
    return [r for r in rows if r["id"] == task_id and (event is None or r["event"] == event)]


def pending():
    # Include the Redis transport's four default priority lists.
    keys = [QUEUE] + [f"{QUEUE}\x06\x16{p}" for p in (3, 6, 9)]
    pipe = broker.pipeline()
    for key in keys:
        pipe.lrange(key, 0, -1)
    pipe.hgetall("unacked").zcard("unacked_index")
    *queues, entries, index = pipe.execute()
    ready = [json.loads(raw)["headers"]["id"] for queue in queues for raw in queue]
    unacked = {tag: json.loads(raw)[0]["headers"]["id"] for tag, raw in entries.items()}
    return {"ready": ready, "unacked": unacked, "index": index}


EMPTY = {"ready": [], "unacked": {}, "index": 0}


def start(candidate, *, trace_qos=True):
    modules = "broker_trace,broker_tasks" if candidate else "broker_trace"
    offset = LOG.stat().st_size if LOG.exists() else 0
    with LOG.open("a") as log:
        worker = subprocess.Popen(
            [sys.executable, "-m", "celery", "-A", "app.tasks:celery_app", "worker",
             "-I", modules, "-Q", QUEUE, "-P", "prefork", "-c", "1", "-l", "INFO",
             "--without-gossip", "--without-mingle", "--without-heartbeat"],
            stdout=log, stderr=subprocess.STDOUT, start_new_session=True,
            env=dict(os.environ, U5_TRACE_QOS="on" if trace_qos else "off"))
    wait(lambda: " ready." in LOG.read_bytes()[offset:].decode(errors="replace"), "worker ready")
    return worker


def stop(worker):
    worker.terminate()
    assert worker.wait(timeout=30) == 0


def submit(name, arg, **options):
    return celery_app.send_task(name, args=[arg], **options).id


def success(task_id, value, *, attempts=1, acks=1, timeout=45):
    def finished():
        return (any(row["result"] == value and row["state"] == "SUCCESS"
                    for row in events(task_id, "outcome")) and len(events(task_id, "ack")) >= acks)
    wait(finished, task_id + " result and ack", timeout)
    assert len(events(task_id, "attempt")) == attempts
    assert len(events(task_id, "ack")) == acks
    assert sum(r["state"] == "SUCCESS" for r in events(task_id, "outcome")) == 1
    return events(task_id)


def seed(token):
    assert broker.dbsize() == 0
    broker.set("fixture-owner", token)
    job = submit(EXAMPLE, "before cutover")
    assert pending()["ready"] == [job]
    worker = start(False)
    trace = success(job, "test task returns before cutover")
    stop(worker)
    assert pending() == EMPTY and broker.save()
    return dict(seed=trace, saved=pending())


def receive_gap():
    # The Redis transport issues BRPOP before it records the reservation.
    # Stop the consumer while Redis can still answer its outstanding command.
    worker = start(True, trace_qos=False)
    def blocked_pop():
        return any(c["cmd"] == "brpop" and "b" in c["flags"] for c in broker.client_list())

    wait(blocked_pop, "outstanding Redis blocking pop")
    os.kill(worker.pid, signal.SIGSTOP)
    wait(lambda: "T (stopped)" in Path(f"/proc/{worker.pid}/status").read_text(), "stopped parent")
    # A blocking read has a finite timeout. Check it is still pending at injection.
    assert blocked_pop() and pending() == EMPTY
    before = broker.info("commandstats")
    job = submit(EXAMPLE, "between pop and reservation")
    wait(lambda: not blocked_pop() and pending() == EMPTY, "reply held by the stopped consumer")
    after = broker.info("commandstats")
    delta = {op: after["cmdstat_" + op]["calls"] - before["cmdstat_" + op]["calls"]
             for op in ("brpop", "lpush")}
    assert delta == {"brpop": 1, "lpush": 1}, delta
    assert not events(job)
    os.killpg(worker.pid, signal.SIGKILL)
    worker.wait(timeout=10)
    time.sleep(13)
    worker = start(True)
    control = submit(EXAMPLE, "after receive gap")
    control_trace = success(control, "test task returns after receive gap")
    stop(worker)
    assert not events(job) and pending() == EMPTY
    return dict(published_id=job, native_transport=True, command_delta=delta,
                events_after_replacement=events(job), wait_seconds=13,
                positive_control=control_trace, after=pending())


def candidate(token):
    assert broker.get("fixture-owner") == token and pending() == EMPTY
    expired = submit(FIXTURE, "expired", expires=datetime.now(timezone.utc) - timedelta(seconds=1))
    control = submit(EXAMPLE, "positive control")
    worker = start(True)
    result = dict(control_worker_pid=worker.pid, visibility_seconds=12)
    result["positive_control"] = success(control, "test task returns positive control")
    wait(lambda: events(expired, "ack"), "expiry ack")
    assert events(expired, "revoked")[0]["expired"] and not events(expired, "attempt")
    result["expired"] = events(expired)
    assert pending() == EMPTY
    result["after_expiry_and_control"] = pending()

    stop(worker)
    # The disconnect check runs with the unmodified Kombu transport.
    worker = start(True, trace_qos=False)
    original_pid = worker.pid
    job = submit(FIXTURE, "outage")
    wait(lambda: events(job, "attempt"), "first execution")
    before = pending()
    assert before["ready"] == [] and list(before["unacked"].values()) == [job] and before["index"] == 1
    Path("/tmp/restart-request").write_text(json.dumps(before))
    wait(lambda: Path("/tmp/restarted").exists(), "host broker restart", 80)
    failure = "Unrecoverable error: AttributeError"
    def reconnected_or_failed():
        return failure in LOG.read_text() or any(r["redelivered"] for r in events(job, "attempt"))

    wait(reconnected_or_failed, "automatic recovery or fatal disconnect", 155)
    recovery = {"original_worker": original_pid}
    if failure in LOG.read_text():
        # A terminally failed parent/child group is fenced before its replacement.
        recovery["automatic_reconnect"] = "FAIL"
        time.sleep(13)  # Observe the failed parent beyond the fixture visibility timeout.
        recovery["exit_before_supervision"] = worker.poll()
        try:
            os.killpg(original_pid, signal.SIGKILL)
            recovery["fenced_process_group"] = True
        except ProcessLookupError:
            recovery["fenced_process_group"] = False
        recovery["exit_after_fence"] = worker.wait(timeout=15)
        recovery["before_replacement"] = pending()
        assert list(recovery["before_replacement"]["unacked"].values()) == [job]
        worker = start(True)
        trace = success(job, "completed outage", attempts=2, timeout=120)
    else:
        recovery["automatic_reconnect"] = "PASS"
        wait(lambda: any(r["state"] == "SUCCESS" for r in events(job, "outcome"))
             and pending() == EMPTY, "native transport result and empty indices")
        trace = events(job)
        stop(worker)
        worker = start(True)
    attempts = events(job, "attempt")
    assert [r["redelivered"] for r in attempts] == [False, True]
    assert attempts[0]["pid"] != attempts[1]["pid"]
    lines = [s for s in LOG.read_text().splitlines() if
             any(word in s for word in ("Connected to redis://", "Connection to broker lost",
                                        "Unrecoverable error", "Cancelling task", "Restoring 1 unacknowledged"))]
    assert pending() == EMPTY
    result["broker_restart"] = dict(before=before, recovery=recovery, reconnect_log=lines,
                                    events=trace, after=pending())

    job = submit(FIXTURE, "retry")
    trace = success(job, "completed retry", attempts=3, acks=3)
    tries = events(job, "attempt")
    delays = [b["time"] - a["time"] for a, b in zip(tries, tries[1:])]
    assert [r["retries"] for r in tries] == [0, 1, 2] and delays[0] >= .95 and delays[1] >= 1.95
    assert [r["state"] for r in events(job, "outcome")] == ["RETRY", "RETRY", "SUCCESS"]
    assert pending() == EMPTY
    result["retry"] = dict(delays_seconds=delays, events=trace, after=pending())

    job = submit(FIXTURE, "child-loss")
    trace = success(job, "completed child-loss", attempts=2)
    assert events(job, "reject")[0]["requeue"] and events(job, "attempt")[1]["redelivered"]
    assert pending() == EMPTY
    result["child_loss"] = dict(events=trace, after=pending())

    job = submit(FIXTURE, "time-limit", time_limit=2)
    wait(lambda: events(job, "ack") and "Hard time limit (2s) exceeded" in LOG.read_text(), "hard timeout")
    timeout_trace = events(job)
    assert len(events(job, "attempt")) == len(events(job, "ack")) == 1, timeout_trace
    assert not any(r["state"] == "SUCCESS" for r in events(job, "outcome")), timeout_trace
    assert pending() == EMPTY, pending()
    result["hard_timeout"] = dict(events=events(job), after=pending(),
        log=[s for s in LOG.read_text().splitlines() if job in s and "time limit" in s.lower()])

    # Stage a quiescent ready backlog with the consumer fenced, then observe
    # a held late-ack job as the compatible prefork worker drains that backlog.
    stop(worker)
    held = submit(FIXTURE, "hold")
    delayed = submit(FIXTURE, "delayed", countdown=5)
    ready = submit(EXAMPLE, "drained")
    snapshot = pending()
    assert set(snapshot["ready"]) == {held, delayed, ready} and snapshot["index"] == 0
    worker = start(True)
    wait(lambda: events(held, "attempt"), "drain barrier")
    inflight = pending()
    assert held in inflight["unacked"].values(), inflight
    Path("/tmp/drain-release").touch()
    drain = [success(held, "completed hold"), success(delayed, "completed delayed"),
             success(ready, "test task returns drained")]
    stop(worker)
    assert pending() == EMPTY
    result["drain"] = dict(before=snapshot, in_flight=inflight, events=drain, after=pending())

    result["receive_gap"] = receive_gap()

    # Model one final compatible publication that must be preserved across rollback.
    held_id = submit(EXAMPLE, "preserved after cutover")
    raw = broker.lindex(QUEUE, 0)
    msg = json.loads(raw)
    assert msg["content-type"] == "application/json" and msg["headers"]["task"] == EXAMPLE
    assert pending() == {"ready": [held_id], "unacked": {}, "index": 0}
    ENVELOPE.write_bytes(raw.encode())
    result["preserved"] = dict(id=held_id, sha256=hashlib.sha256(raw.encode()).hexdigest(), before=pending())
    return result


def rollback(token):
    assert broker.get("fixture-owner") == token and pending() == EMPTY
    raw = ENVELOPE.read_bytes()
    msg = json.loads(raw)
    assert msg["headers"]["task"] == EXAMPLE and msg["content-type"] == "application/json"
    job = msg["headers"]["id"]
    broker.lpush(QUEUE, raw)
    restored = pending()
    assert restored["ready"] == [job]
    worker = start(False)
    trace = success(job, "test task returns preserved after cutover")
    assert pending() == EMPTY
    stop(worker)
    return dict(restored=restored, sha256=hashlib.sha256(raw).hexdigest(), events=trace, after=pending())


def incompatible():
    # Deliver an explicitly disposable unknown task to the actual old registry.
    job = submit(FIXTURE, "unknown-to-legacy")
    assert pending()["ready"] == [job]
    return {"id": job}


def legacy_negative(job):
    worker = start(False)
    wait(lambda: events(job, "reject"), "old worker rejects unregistered task")
    assert "Received unregistered task" in LOG.read_text() and not events(job, "attempt")
    assert not events(job, "reject")[0]["requeue"] and pending() == EMPTY
    stop(worker)
    return dict(events=events(job), after=pending())


if __name__ == "__main__":
    stage, token = sys.argv[1:]
    run = {"seed": seed, "candidate": candidate, "rollback": rollback, "negative": legacy_negative}
    data = incompatible() if stage == "incompatible" else run[stage](token)
    versions = {n: importlib.metadata.version(n) for n in ("celery", "redis", "kombu", "billiard")}
    print(json.dumps(dict(python=platform.python_version(), arch=platform.machine(), packages=versions,
                          redis_server=broker.info("server")["redis_version"], **data)))
