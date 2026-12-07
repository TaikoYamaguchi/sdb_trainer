"""Attach a disposable old worker only after the compatible worker has drained all pushes."""
import hashlib
import json
import secrets
import subprocess
import sys

from broker_qualification import OLD_WORKER
from probe import docker
from run_product import baseline as b, HERE


def main(token, receipt):
    b.endpoint()
    project, containers, _, _ = b.identities(token)
    runner = containers[-1]
    b.resource_check(token,True)
    assert receipt["project"] == project and receipt["result"]["after_drain"] == [0,0,0]
    def run(code):
        output = docker("exec",runner,"python","-c",
                        "from test_safety import require_test_target; require_test_target()\n"+code)
        return json.loads(output.splitlines()[-1])
    get_state = "import json; from product_matrix import snapshot; print(json.dumps(snapshot(),sort_keys=True))"
    before = run(get_state)
    assert all(before[i] == row for i,row in receipt["result"]["after"].items())
    assert all(row["state"] == "accepted" for row in before.values())
    label = "supero.u5.drained=" + secrets.token_hex(12)
    cid = docker("create","--network","container:"+runner,"--label",label,"--read-only","--tmpfs","/tmp",
                 "-e","PYTHONPATH=/tmp","-w","/tmp",OLD_WORKER,"sleep","infinity")
    try:
        docker("start",cid)
        files = {n:(HERE/n).read_text() for n in ("broker_trace.py","broker_cases.py")}
        for name in ("app/__init__.py","app/core/__init__.py","app/tasks.py","app/core/celery_app.py"):
            files[name]=subprocess.check_output(["git","show","5052a8a1:backend/"+name],cwd=b.ROOT,text=True)
        docker("exec","-i",cid,"python","-c",
               "import json,pathlib,sys\nfor name,s in json.load(sys.stdin).items():\n"
               " p=pathlib.Path(name);p.parent.mkdir(parents=True,exist_ok=True);p.write_text(s)",stdin=json.dumps(files))
        job=run('''import json
from fastapi.testclient import TestClient
from app.main import app
from redis import Redis
r=Redis(host="redis")
assert r.llen("main-queue")==r.hlen("unacked")==0
with TestClient(app) as client:
    assert client.get("/api/v1/task").json()=={"message":"success"}
wire=json.loads(r.lindex("main-queue",0))
assert wire["headers"]["task"]=="app.tasks.example_task"
print(json.dumps(wire["headers"]["id"]))''')
        result=json.loads(docker("exec",cid,"python","-c",
                         'from broker_cases import *\nw=start(False); rows=success(sys.argv[1],"test task returns Hello World");'
                         'stop(w);assert pending()==EMPTY;print(json.dumps(rows))',job))
        assert before==run(get_state)
    finally:
        info=json.loads(docker("inspect",cid))[0]
        assert info["Config"]["Labels"].get("supero.u5.drained")==label.split("=")[1]
        docker("rm","-f",cid)
        b.resource_check(token,True)
    print(json.dumps(dict(project=project,legacy_image=OLD_WORKER,control=job,events=result,
                          unchanged_intents=sorted(before),states_sha256=hashlib.sha256(
                              json.dumps(before,sort_keys=True).encode()).hexdigest()),indent=2))


if __name__=="__main__":
    with open(sys.argv[2]) as receipt:
        main(sys.argv[1],json.load(receipt))
