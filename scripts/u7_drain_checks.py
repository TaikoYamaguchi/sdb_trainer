"""Isolated planned-restart acceptance checks on the admitted U7 fixture."""
import concurrent.futures
import re
import time

from u7_stack import docker, require


def qualify_drain(f, uploaded, query):
    """Interleave a real view update and a second reader with an ordinary stop."""
    backend, postgres = f.cid("backend"), f.cid("postgres")
    video_id = int(uploaded["row"])
    views_sql = 'SELECT views FROM "temporaryVideo" WHERE id=' + str(video_id)
    before = int(query(views_sql))
    old_boot = query("SELECT pg_postmaster_start_time()")
    waiting = ("SELECT count(*) FROM pg_stat_activity WHERE datname=current_database() "
               "AND wait_event_type='Lock' AND query LIKE 'UPDATE %temporaryVideo%'")
    hold = b"""
import sys, time
from pathlib import Path
from test_safety import require_test_target
require_test_target()
from app.db.session import engine
from sqlalchemy import text
with engine.begin() as conn:
    conn.execute(text('SELECT id FROM "temporaryVideo" WHERE id=:pk FOR UPDATE'), {"pk":int(sys.argv[1])}).one()
    Path('/tmp/u7-row-held').touch()
    deadline = time.monotonic()+45
    while not Path('/tmp/u7-row-release').exists():
        if time.monotonic() >= deadline:
            raise RuntimeError('fixture row deadline')
        time.sleep(.05)
"""
    fetch = ("import requests,sys; r=requests.get(sys.argv[1],headers={'Range':'bytes=0-7'},timeout=59); "
             "assert r.status_code==206 and r.content==b'u7-media',r.status_code; print(r.status_code)")
    url = "http://nginx/api/videos/" + uploaded["name"]
    def range_request():
        return int(docker("exec", backend, "python", "-c", fetch, url).stdout)
    def wait_until(predicate, description, duration=10):
        deadline = time.monotonic() + duration
        while time.monotonic() < deadline:
            if predicate():
                return
            time.sleep(.1)
        raise RuntimeError("timed out waiting for " + description)
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        holder = pool.submit(docker, "exec", "-i", backend, "python", "-", str(video_id), data=hold)
        try:
            wait_until(lambda: docker("exec",backend,"test","-f","/tmp/u7-row-held",check=False).returncode==0,"fixture lock")
            first = pool.submit(range_request)
            wait_until(lambda: query(waiting) == "1", "first API update")
            restart = pool.submit(f.compose, "restart", "postgres")
            wait_until(lambda: docker("exec",backend,"test","!","-e","/run/supero-http-drain/accepting",
                                      check=False).returncode==0,"withdrawn admission")
            closed = time.monotonic()
            second = pool.submit(range_request)
            time.sleep(12)
            require(not first.done() and not second.done() and query(waiting)=="1", "drain interleaving differed")
            held = time.monotonic()-closed
        finally:
            docker("exec",backend,"touch","/tmp/u7-row-release")
        holder.result()
        statuses = [first.result(), second.result()]
        restart.result()
    new_boot = query("SELECT pg_postmaster_start_time()")
    require(old_boot!=new_boot and int(query(views_sql))==before+2, "planned restart lost or replayed a committed update")
    logs = docker("logs",postgres)
    events = re.findall(rb"supero-http-drain (closed|drained|exit-0|open) ([0-9.]+)",logs.stdout)
    require([key for key,_ in events[-4:]] == [b"closed",b"drained",b"exit-0",b"open"], "missing clean DB stop/start evidence")
    closed_at, drained, stopped, opened = (float(value) for _, value in events[-4:])
    intervals = [round(drained-closed_at,2),round(stopped-drained,2),round(opened-stopped,2)]
    require(12<=intervals[0]<=20 and 0<=intervals[1]<=5 and 0<=intervals[2]<=20, "restart exceeded qualification bounds")
    return dict(statuses=statuses, views_delta=2, held_seconds=round(held,2), drain_stop_start_seconds=intervals,
                old_postmaster=old_boot,new_postmaster=new_boot)


def qualify_admission_timeout(f, uploaded, query):
    """Close this owned fixture marker while tracking the client-visible deadline."""
    postgres, backend = f.cid("postgres"), f.cid("backend")
    marker = "/run/supero-http-drain/accepting"
    sql = 'SELECT views FROM "temporaryVideo" WHERE id=' + str(int(uploaded["row"]))
    before = query(sql)
    docker("exec",postgres,"rm",marker)
    try:
        probe = ("import requests,sys,time; start=time.monotonic(); r=requests.get(sys.argv[1],timeout=59); "
                 "print(r.status_code,time.monotonic()-start)")
        reply = docker("exec",backend,"python","-c",probe,"http://nginx/api/videos/"+uploaded["name"]).stdout.split()
        duration = float(reply[1])
        require(reply[0]==b"503" and 49<=duration<59 and query(sql)==before, "unadmitted request changed data or missed deadline")
        docker("exec",postgres,"flock","-xn","/run/supero-http-drain/project.lock","true")
    finally:
        docker("exec",postgres,"touch",marker)
    return dict(status=503, seconds=round(duration,2), views_delta=0, exclusive_lock_available=True)


def startup_controls(f):
    """Use only fresh mount points and a fake, slow pre-postmaster shell."""
    from u7_stack import LABEL, base, u6
    script = base.ROOT / "scripts/postgres-drain.sh"
    guard = f.directory / "slow-start.sh"
    guard.write_text("trap '' INT\ntouch /tmp/guard-started\nwhile true; do sleep 1; done\n")
    args = ["--network","none","--pull","never","--label",f"{LABEL}={f.token}",
            "--stop-signal","TERM","--entrypoint","/bin/bash",
            "--mount",f"type=bind,src={script},dst=/supervisor,readonly",
            "--mount",f"type=bind,src={guard},dst=/usr/local/bin/supero-start-verified,readonly",
            "-e","SUPERO_HTTP_DRAIN_PROJECT="+f.project]
    mounts = ["/var/lib/postgresql", "/run/supero-admission", "/run/supero-http-drain"]
    tmpfs = [item for dest in mounts for item in ("--tmpfs", dest)]
    cid = docker("run","-d",*args,*tmpfs,u6.PG19,"/supervisor","postgres").stdout.decode().strip()
    try:
        for _ in range(50):
            if not docker("exec",cid,"test","-f","/tmp/guard-started",check=False).returncode:
                break
            time.sleep(.1)
        else:
            raise RuntimeError("fixture guard did not start")
        docker("stop","--time","8",cid)
        state = base.inspect("container",cid)["State"]
        require(not state["Running"] and state["ExitCode"] not in (0,137) and not state["OOMKilled"],
                "startup cancellation did not fail closed before escalation")
    finally:
        require(base.inspect("container",cid)["Config"]["Labels"].get(LABEL)==f.token,"unexpected control container")
        docker("rm","-f",cid)

    for crossed in mounts[:2]:
        shared = f.directory / ("crossed-" + crossed.rsplit("/",1)[-1])
        shared.mkdir()
        storage = []
        for dest in mounts:
            if dest in (crossed, mounts[2]):
                storage += ["--mount",f"type=bind,src={shared},dst={dest}"]
            else:
                storage += ["--tmpfs",dest]
        p = docker("run","--rm",*args,*storage,u6.PG19,"/supervisor","postgres",check=False)
        require(p.returncode==1 and b"invalid HTTP coordination store" in p.stderr and not any(shared.iterdir()),
                "crossed coordination volume was changed or admitted")
    return {"pre_ready_exit":state["ExitCode"], "crossed_mounts_unchanged":2}
