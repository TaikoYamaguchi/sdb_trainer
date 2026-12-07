"""Fence producers with ready, reserved and DB-delayed work, then drain on the candidate."""
import json
import os
import signal
import subprocess
import sys
from threading import Event, Thread

from test_safety import require_test_target
require_test_target()
from fastapi.testclient import TestClient
from redis import Redis
from app.main import app
from product_matrix import (Receiver, ThreadingHTTPServer, create_events, posts, snapshot,
                            stop, trace, wait_for)

entered, release = Event(), Event()


class DrainReceiver(Receiver):
    def do_POST(self):
        if len(posts) == 1 and "drainfollower" in posts and not entered.is_set():
            entered.set()
            release.wait(20)
        return super().do_POST()


def main():
    broker = Redis(host="redis", decode_responses=True)
    def counts():
        return [broker.llen("main-queue"),broker.hlen("unacked"),broker.zcard("unacked_index")]
    assert counts() == [0,0,0]
    with TestClient(app) as client:
        entries=create_events(client,"drain",[["reject","ok"],["ok"],["ok"]])
    server=ThreadingHTTPServer(("127.0.0.1",0), DrainReceiver)
    Thread(target=server.serve_forever,daemon=True).start()
    with open("/tmp/u5-drain-worker.log","wb") as stream:
        worker=subprocess.Popen([sys.executable,"-m","celery","-A","product_fixture","worker",
                                 "-Q","main-queue","-c","1","-l","INFO"],
                                env=dict(os.environ,U5_RECEIVER_PORT=str(server.server_port)),
                                start_new_session=True,stdout=stream,stderr=subprocess.STDOUT)
    scanner=None
    try:
        def scan():
            return subprocess.Popen([sys.executable,"-m","app.worker","scan"],start_new_session=True)
        scanner=scan()
        assert entered.wait(20)
        stop(scanner)
        scanner=None
        staged=counts()
        assert staged[0] >= 1 and staged[1] >= 1 and staged[1] == staged[2], staged
        # Avoid selecting the in-flight row FOR UPDATE. Other readers can see the committed reservation.
        rows=snapshot()
        history=next(i for i,k in entries.items() if k=="drainfollower")
        assert rows[history]["state"]=="pending" and rows[history]["slots"][-1]["outcome"]=="retryable"
        release.set()
        scanner=scan()
        wait_for(lambda:all(snapshot()[i]["state"]=="accepted" for i in entries),"drain due retry",90)
        stop(scanner)
        scanner=None
        wait_for(lambda:counts()==[0,0,0],"ready/unacked drain",10)
        final=snapshot()
        assert all(sum(r["accepted"] for r in posts[k])==1 for k in entries.values())
        return dict(at_fence=staged,delayed_intent=history,before={i:rows[i] for i in entries},
                    after={i:final[i] for i in entries},posts=posts,after_drain=counts(),
                    observed_acks=[r for r in trace() if r["event"]=="ack"])
    finally:
        release.set()
        if scanner:
            stop(scanner)
        stop(worker)
        server.shutdown()
        server.server_close()


if __name__=="__main__":
    result=main()
    print("U5_RECEIPT")
    print(json.dumps(result,indent=2))
