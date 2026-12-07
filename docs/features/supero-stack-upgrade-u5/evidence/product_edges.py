"""Transaction, task limit, revoked eligibility and post-commit death regressions."""
import json
import os
from pathlib import Path
import signal
import subprocess
import sys
from threading import Thread
import time

from test_safety import require_test_target
require_test_target()
from fastapi.testclient import TestClient
from sqlalchemy import select, func
from app.main import app
from app.db import models
from app.db.session import SessionLocal
from app.tasks import celery_app
from product_matrix import (Receiver, ThreadingHTTPServer, create_events, posts, rules,
                            snapshot, start_worker, stop, trace, wait_for)
from product_boundaries import counts


def main():
    assert counts()==[0,0,0]
    pending = {}
    with SessionLocal() as db:
        assert not db.scalar(select(models.User).where(models.User.username.like("edge%")))
    with TestClient(app) as client:
        for name, scenario in (("hidden",["reject","ok"]),("timeout",["kill_yes","ok"]),
                               ("postcommit",["ok"]),("lateinvalid",["lost_yes","invalid"]),
                               ("contended",["ok"])):
            item = create_events(client,"edge"+name,[scenario,None,None])
            [(i,k)] = item.items()
            pending[name]=(i,k)
        # Roll back both legitimate comment branches after their body and intents flush.
        origin, _ = pending["postcommit"]
        with SessionLocal() as db:
            history_id = db.get(models.PushIntent,origin).source_id
            author = db.scalar(select(models.User).where(models.User.username=="edgepostcommitauthor"))
            author.fcm_token = "edgeowner"
            mention = db.scalar(select(models.User).where(models.User.username=="edgepostcommitwriter"))
            mention.fcm_token = "edgemention"
            db.commit()
        payload=dict(history_id=history_id,reply_id=0,writer_email="edgepostcommitwriter@example.invalid",
                     writer_nickname="edgepostcommitwriter",content="@edgepostcommitwriter rollback")
        headers={"x-forwarded-for":"192.0.2.1"}
        with SessionLocal() as db:
            before=(db.scalar(select(func.count()).select_from(models.Comment)),
                    db.scalar(select(func.count()).select_from(models.PushIntent)))
        class CommitFailureSession(SessionLocal.class_):
            def commit(self):
                self.flush()
                assert len(self.scalars(select(models.PushIntent).where(
                    models.PushIntent.body==payload["content"])).all())==2
                raise RuntimeError("injected commit failure")
        factory=app.state.session_factory
        try:
            app.state.session_factory=lambda:CommitFailureSession(bind=SessionLocal.kw["bind"])
            with TestClient(app,raise_server_exceptions=False) as failed:
                assert failed.post("/api/comments",json=payload,headers=headers).status_code==500
        finally:
            app.state.session_factory=factory
        with SessionLocal() as db:
            after=(db.scalar(select(func.count()).select_from(models.Comment)),
                   db.scalar(select(func.count()).select_from(models.PushIntent)))
        assert before==after
        suppressed=client.post("/api/comments",json=dict(payload,writer_email="edgepostcommitauthor@example.invalid",
                               content="@unregistered no target"),headers=headers)
        assert suppressed.status_code==200
        with SessionLocal() as db:
            assert db.scalar(select(func.count()).select_from(models.PushIntent))==before[1]

    receiver=ThreadingHTTPServer(("127.0.0.1",0),Receiver)
    Thread(target=receiver.serve_forever,daemon=True).start()
    workers=[]
    scanner=None
    forced={}
    try:
        # Signal the observation arm only for the known postcommit ID.
        post_id=str(pending["postcommit"][0])
        arm=Path("/tmp/u5-after-commit-"+post_id)
        arm.touch()
        workers.append(start_worker(receiver.server_port,"edges"))
        wait_for(lambda:" ready." in Path("/tmp/u5-matrix-worker-edges.log").read_text(),"ready",20)
        target=pending["contended"][0]
        with SessionLocal.begin() as writer:
            source=writer.get(models.PushIntent,target).source_id
            writer.get(models.History,source,with_for_update=True)
            call=celery_app.send_task("app.tasks.deliver_notification",args=[1,target]).id
            wait_for(lambda:any(r["id"]==call and r["event"]=="outcome" and r["result"]=="busy"
                                for r in trace()),"deferred contended source lock",8)
            # Producer continues and commits its normal user write while holding its history row.
            user=writer.scalar(select(models.User).where(models.User.username=="edgecontendedwriter"))
            user.comment_cnt+=1
        assert not snapshot()[target]["slots"]
        first=celery_app.send_task("app.tasks.deliver_notification",args=[1,int(post_id)]).id
        wait_for(lambda:arm.with_suffix(".done").exists(),"DB result before broker ACK",15)
        assert snapshot()[int(post_id)]["state"]=="accepted"
        assert not any(r["event"]=="ack" and r["id"]==first for r in trace())
        stop(workers.pop(),signal.SIGKILL)
        workers.append(start_worker(receiver.server_port,"edge-replacement"))
        # Whole worker's actual hard limit kills the child after the receiver accepted.
        timeout_id,timeout_token=pending["timeout"]
        forced["timeout"]=celery_app.send_task("app.tasks.deliver_notification",args=[1,timeout_id],time_limit=5).id
        wait_for(lambda:posts.get(timeout_token),"provider saw timed-out child POST",20)
        scanner=subprocess.Popen([sys.executable,"-m","app.worker","scan"],start_new_session=True)
        hidden_id,hidden_token=pending["hidden"]
        wait_for(lambda:posts.get(hidden_token),"retryable pre-accept rejection",20)
        with SessionLocal.begin() as db:
            row=db.get(models.History,db.get(models.PushIntent,hidden_id).source_id)
            row.isVisible=False
        expected={"hidden":"suppressed","timeout":"accepted","postcommit":"accepted",
                  "lateinvalid":"unknown","contended":"accepted"}
        wait_for(lambda:all(snapshot()[pending[n][0]]["state"]==state for n,state in expected.items()),
                 "terminal edge cases",145)
        wait_for(lambda:any(r["id"]==first and r["event"]=="ack" for r in trace()),"redelivered success ACK",150)
        rows=snapshot()
        counts_by_case={n:len(posts[k]) for n,(i,k) in pending.items()}
        assert counts_by_case=={"hidden":1,"timeout":2,"postcommit":1,"lateinvalid":2,"contended":1}
        assert any(r["id"]==first and r["event"]=="attempt" and r["redelivered"] for r in trace())
        assert "Hard time limit" in Path("/tmp/u5-matrix-worker-edge-replacement.log").read_text()
        wait_for(lambda:counts()==[0,0,0],"queue drained",15)
        return dict(commit_rollback=dict(before=before,after=after), postcommit_task=first,
                    hard_limit_task=forced["timeout"], contended_task=call,pending=counts(),
                    rows={n:dict(intent=i,row=rows[i],posts=posts[k]) for n,(i,k) in pending.items()},
                    trace=[r for r in trace() if r["id"] in {first,call,forced["timeout"]}])
    finally:
        if scanner:
            stop(scanner)
        for process in workers:
            stop(process)
        receiver.shutdown()
        receiver.server_close()


if __name__=="__main__":
    result=main()
    print("U5_RECEIPT")
    print(json.dumps(result,indent=2))
