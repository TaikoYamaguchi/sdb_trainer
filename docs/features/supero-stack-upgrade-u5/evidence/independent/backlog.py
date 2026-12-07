import json
import os
from pathlib import Path
import re
import signal
import subprocess
import sys
import time

from test_safety import require_test_target
require_test_target()
from app.main import app
from app.tasks import celery_app
from redis import Redis

broker = Redis(host="redis")
def pending():
    return [broker.llen("main-queue"),broker.hlen("unacked"),broker.zcard("unacked_index")]
assert pending() == [0,0,0]
assert not Path("/tmp/u5-backlog-trace").exists()
original = [celery_app.send_task("app.tasks.example_task", args=["independent busy control"]).id for _ in range(5)]
assert pending() == [5,0,0]
launched=time.monotonic()
with open("/tmp/u5-backlog-supervisor.log","wb") as log:
    child=subprocess.Popen([sys.executable,"-m","app.worker"], env=dict(os.environ,U5_INDEPENDENT_BUSY="1",PYTHONPATH="/tmp/u5-backlog:/app"), stdout=log, stderr=subprocess.STDOUT)
try:
    while (elapsed:=time.monotonic()-launched) < 126:
        trace_path=Path("/tmp/u5-backlog-trace")
        trace=[json.loads(s) for s in trace_path.read_text().splitlines()] if trace_path.exists() else []
        out=Path("/tmp/u5-backlog-supervisor.log").read_text(errors="replace")
        ready=re.findall(r"Consumer ready, boot=([a-f0-9]+) probe=([a-f0-9]+)",out)
        if child.poll() is not None:
            raise AssertionError((child.returncode, out[-2000:]))
        matching = [row for row in trace if row["id"] in original]
        if len(matching)==5 and ready and pending()==[0,0,0]:
            break
        time.sleep(.25)
    else: raise AssertionError("No healthy completion after backlog")
    assert matching[-1]["at"]-launched>75
    assert [row["id"] for row in matching] == original
    assert all(row["result"]=="test task returns independent busy control" for row in matching)
    assert len({row["boot"] for row in matching}) == 1 and matching[0]["boot"]==ready[-1][0]
    assert "missed probe" not in out and child.poll() is None
    receipt=dict(supervisor_pid=child.pid,ready=ready,elapsed=round(elapsed,3),trace=trace,final=pending())
finally:
    child.terminate()
    child.wait(timeout=25)
print(json.dumps(receipt))
