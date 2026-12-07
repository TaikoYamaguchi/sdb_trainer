"""Actual producer, Redis pop-before-reserve, eligibility and registration checks."""
import json
import os
from pathlib import Path
import signal
import subprocess
import sys
from threading import Thread
import time
from datetime import datetime, timedelta, timezone

from test_safety import require_test_target
require_test_target()
from fastapi.testclient import TestClient
from redis import Redis
from sqlalchemy import select
from app.db.models import PushIntent, User
from app.db.session import SessionLocal
from app.main import app
from app.tasks import celery_app
from conftest import make_user
from product_matrix import (Receiver, ThreadingHTTPServer, create_events, posts, rules,
                            snapshot, start_worker, stop, trace, wait_for)

broker = Redis(host="redis", decode_responses=True)


def counts():
    return [broker.llen("main-queue"), broker.hlen("unacked"), broker.zcard("unacked_index")]


def gap(client, port, number):
    cases = [None, None, None]
    cases[number] = ["ok"]
    worker = scanner = None
    barrier = Path("/tmp/u5-gap-" + str(number))
    try:
        def blocked():
            return any(c["cmd"] == "brpop" and "b" in c["flags"] for c in broker.client_list())
        entries = create_events(client, "gap" + str(number), cases)
        [(intent_id, key)] = entries.items()
        scanner = subprocess.Popen([sys.executable, "-c",
            "import product_fixture; from app.worker import scanner; scanner()"],
            env=dict(os.environ, U5_PUBLISH_BARRIER=str(barrier)), start_new_session=True)
        wait_for(barrier.exists, "normal scanner ready to publish", 10)
        worker = start_worker(port, "gap" + str(number))
        wait_for(lambda: " ready." in Path(f"/tmp/u5-matrix-worker-gap{number}.log").read_text(),
                 "consumer ready after mingle", 25)
        wait_for(blocked, "idle consumer blocked in native Redis BRPOP", 10)
        os.kill(worker.pid, signal.SIGSTOP)
        wait_for(lambda: "T (stopped)" in Path(f"/proc/{worker.pid}/status").read_text(),
                 "stopped parent", 3)
        assert counts() == [0,0,0] and blocked()
        before = broker.info("commandstats")
        barrier.with_suffix(".release").touch()
        def published():
            return [r["id"] for r in trace() if r["event"] == "published" and r["intent"] == intent_id]
        wait_for(published, "scanner publication", 5)
        initial = published()[0]
        after = broker.info("commandstats")
        delta = {op: after["cmdstat_"+op]["calls"] - before.get("cmdstat_"+op,{}).get("calls",0)
                 for op in ("brpop","lpush")}
        assert delta == {"brpop":1,"lpush":1} and not blocked() and counts() == [0,0,0], delta
        assert not posts.get(key) and not any(r["id"] == initial and r["event"] == "attempt" for r in trace())
        assert snapshot()[intent_id]["published"] != "None"
        stop(worker, signal.SIGKILL)
        worker = start_worker(port, "recover" + str(number))
        wait_for(lambda: snapshot()[intent_id]["state"] == "accepted", "scanner recovered lost intent", 45)
        ids = published()
        assert len(ids) >= 2 and ids[0] != ids[1]
        duplicate = celery_app.send_task("app.tasks.deliver_notification", args=[1,intent_id]).id
        wait_for(lambda: any(r["id"] == duplicate and r["event"] == "ack" for r in trace()),"duplicate ACK",15)
        wait_for(lambda: counts() == [0,0,0],"empty",10)
        events = [r for r in trace() if r["id"] in {*ids,duplicate}]
        assert all(r["event"] == "published" for r in events if r["id"] == initial)
        assert any(r["id"] == ids[1] and r["event"] == "ack" for r in events)
        assert len(posts[key]) == 1 and posts[key][0]["accepted"]
        return dict(intent=intent_id, delta=delta, ids=ids, duplicate=duplicate, posts=posts[key],
                    row=snapshot()[intent_id], events=events, pending=counts())
    finally:
        if scanner:
            stop(scanner)
        if worker:
            stop(worker, signal.SIGKILL)


def ownership(client, port):
    entries = create_events(client, "ownership", [["ok"],["ok"],["ok"]])
    history, comment, mention = list(entries)
    with SessionLocal.begin() as db:
        recipient_id = db.get(PushIntent,history).recipient_id
        other = db.scalar(select(User).where(User.username == "gap0writer"))
        other.fcm_token = entries[history]
        target = db.get(User, db.get(PushIntent,comment).recipient_id)
        reassigned = db.scalar(select(User).where(User.username == "gap1writer"))
        reassigned.fcm_token, target.fcm_token = target.fcm_token, None
        db.get(PushIntent,mention).expires_at = datetime.now(timezone.utc)-timedelta(seconds=1)
    worker = start_worker(port, "ownership")
    scanner = subprocess.Popen([sys.executable,"-m","app.worker","scan"],start_new_session=True)
    try:
        def held():
            rows = snapshot()
            return rows if [rows[i]["state"] for i in entries] == ["held","held","suppressed"] else None
        first = wait_for(held, "dispute, clear and expiry", 30)
        assert all(not posts.get(key) for key in entries.values())
        dup = [celery_app.send_task("app.tasks.deliver_notification",args=[1,i]).id for i in entries]
        wait_for(lambda: {r["id"] for r in trace() if r["event"]=="ack"}.issuperset(dup),"held ACK",15)
        with SessionLocal.begin() as db:
            other = db.scalar(select(User).where(User.username == "gap0writer"))
            other.fcm_token = None
        login = client.post("/api/token",data={"username":"ownershipfollower@example.invalid",
                           "password":"synthetic-u1-password"})
        assert login.status_code == 200, login.status_code
        bearer = login.json()["access_token"]
        response = client.patch("/api/v1/user/fcm_token", json={"fcm_token":entries[history]},
                                headers={"Authorization":"Bearer "+bearer})
        assert response.status_code == 200, response.status_code
        wait_for(lambda: snapshot()[history]["state"] == "accepted","original recipient re-registered",20)
        assert len(posts[entries[history]])==1 and not posts.get(entries[comment]) and not posts.get(entries[mention])
        return dict(before={i:first[i] for i in entries}, after={i:snapshot()[i] for i in entries},
                    duplicate_acks=dup, post_counts={i:len(posts.get(k,[])) for i,k in entries.items()})
    finally:
        stop(scanner)
        stop(worker)


def main():
    assert counts() == [0,0,0] and not snapshot()
    receiver = ThreadingHTTPServer(("127.0.0.1",0),Receiver)
    thread = Thread(target=receiver.serve_forever, daemon=True)
    thread.start()
    try:
        with TestClient(app) as client:
            gaps = []
            for number in range(3):
                gaps.append(gap(client,receiver.server_port,number))
                Path("/tmp/u5-gap-receipts.json").write_text(json.dumps(gaps))
            owned = ownership(client,receiver.server_port)
        return dict(receive_gaps=gaps, eligibility=owned)
    finally:
        receiver.shutdown()
        receiver.server_close()


if __name__ == "__main__":
    result = main()
    print("U5_RECEIPT")
    print(json.dumps(result, indent=2))
