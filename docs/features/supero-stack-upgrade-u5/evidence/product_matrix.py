"""Run inside a newly staged G0 runner. The observer alone knows which POSTs were accepted."""
import json
import os
from pathlib import Path
import signal
import subprocess
import sys
from threading import Lock, Thread
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

from test_safety import require_test_target

require_test_target()
from fastapi.testclient import TestClient
from redis import Redis
from sqlalchemy import select
from app.main import app
from app.db.models import PushAttempt, PushIntent, User
from app.db.session import SessionLocal
from app.tasks import celery_app
from conftest import make_user


def wait_for(check, description, seconds):
    end = time.monotonic() + seconds
    while time.monotonic() < end:
        value = check()
        if value:
            return value
        time.sleep(.2)
    raise AssertionError("Timed out waiting for " + description)


def snapshot():
    with SessionLocal() as db:
        intents = db.scalars(select(PushIntent).order_by(PushIntent.id)).all()
        return {row.id: dict(kind=row.kind, state=row.state, reason=row.reason,
                             published=str(row.published_at), recipient=row.recipient_id,
                             slots=[dict(slot=a.slot, outcome=a.outcome, reason=a.reason,
                                         reserved=str(a.reserved_at), observed=str(a.observed_at))
                                    for a in db.scalars(select(PushAttempt).where(
                                        PushAttempt.intent_id == row.id).order_by(PushAttempt.slot))])
                for row in intents}


lock = Lock()
posts = {}
rules = {}


class Receiver(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def do_POST(self):
        assert self.path == "/v1/projects/u5/messages:send"
        assert self.headers["Authorization"] == "Bearer synthetic"
        message = json.loads(self.rfile.read(int(self.headers["Content-Length"])))["message"]
        key = message["token"]
        with lock:
            events = posts.setdefault(key, [])
            policy = rules[key]
            action = policy[min(len(events), len(policy) - 1)]
            events.append(dict(time=time.monotonic(), action=action, payload=message["notification"],
                               accepted=action in ("ok", "lost_yes", "kill_yes")))
        if action.startswith("lost") or action == "kill_yes":
            if action == "kill_yes":
                time.sleep(4)
            self.close_connection = True
            return
        code = {"ok": 200, "reject": 429, "auth": 401, "invalid": 404, "redirect": 307,
                "longer": 429}[action]
        body = b'{"name":"projects/u5/messages/observed"}' if code == 200 else b'{}'
        self.send_response(code)
        if action == "longer":
            self.send_header("Retry-After", "66")
        if action == "redirect":
            self.send_header("Location", "/unexpected")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


def create_events(client, prefix, scenarios):
    with SessionLocal() as db:
        author, follower, writer = [
            make_user(db, name + "@example.invalid") for name in
            (prefix + "author", prefix + "follower", prefix + "writer")]
        author.liked = [follower.email]
        # All three recipients get distinct synthetic installation tokens.
        for user, scenario in zip((follower, author, writer), scenarios):
            if scenario is not None:
                user.fcm_token = user.username + ("delayed" if scenario[0] == "kill_yes" else "")
                rules[user.fcm_token] = scenario
        email, nickname, writer_email, writer_name = author.email, author.nickname, writer.email, writer.nickname
        recipients = [follower.id, author.id, writer.id]
        db.commit()
    headers = {"x-forwarded-for": "192.0.2.1"}
    history = client.post("/api/historycreate", json=dict(user_email=email, nickname=nickname,
                          exercises=[], new_record=0, workout_time=20, like=[], dislike=[],
                          image=[], comment=""), headers=headers)
    assert history.status_code == 200, history.status_code
    comment = client.post("/api/comments", json=dict(history_id=history.json()["id"], reply_id=0,
                          writer_email=writer_email, writer_nickname=writer_name,
                          content="@" + writer_name + " synthetic"), headers=headers)
    assert comment.status_code == 200, comment.status_code
    rows = snapshot()
    return {next(i for i, row in rows.items() if row["recipient"] == user): key
            for user, name, scenario in zip(recipients, ("follower","author","writer"),scenarios)
            if scenario for key in [prefix + name + ("delayed" if scenario[0] == "kill_yes" else "")]}


def start_worker(port, ordinal):
    log = open(f"/tmp/u5-matrix-worker-{ordinal}.log", "wb")
    try:
        return subprocess.Popen([sys.executable, "-m", "celery", "-A", "product_fixture",
                                 "worker", "-Q", "main-queue", "-c", "2", "-P", "prefork",
                                 "-n", f"u5-{ordinal}@%h", "-l", "INFO"],
                                env=dict(os.environ, U5_RECEIVER_PORT=str(port)),
                                stdout=log, stderr=subprocess.STDOUT, start_new_session=True)
    finally:
        log.close()


def stop(process, sig=signal.SIGTERM):
    if process.poll() is None:
        os.killpg(process.pid, sig)
    process.wait(timeout=35)


def trace():
    path = Path("/tmp/broker-trace.jsonl")
    return [json.loads(line) for line in path.read_text().splitlines()] if path.exists() else []


def main():
    broker = Redis(host="redis")
    def counts():
        return [broker.llen("main-queue"), broker.hlen("unacked"), broker.zcard("unacked_index")]
    assert counts() == [0, 0, 0] and not snapshot() and not trace()
    effects = {}
    expected = {}
    rulesets = [
        (["ok"], ["reject","ok"], ["lost_yes","ok"]),
        (["lost_no","ok"], ["lost_yes"]*3, ["lost_no"]*3),
        (["reject"]*3, ["invalid"], ["auth","ok"]),
        (["longer","ok"], ["redirect","ok"], ["kill_yes","ok"]),
    ]
    with TestClient(app) as client:
        for idx, ruleset in enumerate(rulesets):
            entries = create_events(client, f"g{idx}", ruleset)
            effects.update(entries)
            for (intent_id, _), actions in zip(entries.items(), ruleset):
                accepted = sum(a in ("ok","lost_yes","kill_yes") for a in actions)
                state = ("accepted" if "ok" in actions else
                         "failed" if all(a in ("reject","invalid") for a in actions) else "unknown")
                expected[intent_id] = (len(actions), accepted, state)
    receiver = ThreadingHTTPServer(("127.0.0.1",0), Receiver)
    thread = Thread(target=receiver.serve_forever, daemon=True)
    thread.start()
    workers = []
    scanner = None
    try:
        workers.append(start_worker(receiver.server_port,1))
        scanner = subprocess.Popen([sys.executable,"-m","app.worker","scan"], start_new_session=True)
        # Kill the worker before its first reply or result commit, after the observer accepted.
        wait_for(lambda: posts.get("g3writerdelayed"), "first accepted crash request", 50)
        stop(workers[0], signal.SIGKILL)
        workers.append(start_worker(receiver.server_port,2))
        duplicates = [celery_app.send_task("app.tasks.deliver_notification",args=[1,i]).id
                      for i in effects for _ in range(2)]
        def complete():
            rows = snapshot()
            return rows if all(rows[i]["state"] == values[2] for i,values in expected.items()) else None
        final = wait_for(complete, "all due retry deadlines and terminal writes", 470)
        for i,key in effects.items():
            events = posts[key]
            n, accepted, state = expected[i]
            assert len(events) == n == len(final[i]["slots"]), (key,events,final[i])
            assert sum(e["accepted"] for e in events) == accepted
            if n >= 2:
                minimum = 66 if rules[key][0] == "longer" else 60
                assert events[1]["time"]-events[0]["time"] >= minimum
            if n == 3:
                assert events[2]["time"]-events[1]["time"] >= 300
        again = [celery_app.send_task("app.tasks.deliver_notification",args=[1,i]).id for i in effects]
        wait_for(lambda: {r["id"] for r in trace() if r["event"] == "ack"}.issuperset(again),
                 "terminal duplicate acknowledgments", 30)
        wait_for(lambda: counts() == [0,0,0], "empty broker", 150)
        assert snapshot() == final and all(len(posts[key]) == expected[i][0] for i,key in effects.items())
        return dict(by_intent={i: dict(**final[i], posts=posts[key]) for i,key in effects.items()},
                    duplicates=duplicates, after_terminal=again, pending=counts(), trace=trace())
    finally:
        if scanner:
            stop(scanner)
        for worker in workers:
            stop(worker)
        receiver.shutdown()
        receiver.server_close()


if __name__ == "__main__":
    result = main()
    print("U5_RECEIPT")
    print(json.dumps(result, indent=2))
