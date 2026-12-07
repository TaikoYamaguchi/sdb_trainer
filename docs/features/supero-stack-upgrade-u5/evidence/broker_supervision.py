"""Project only the Compose restart policy into the isolated qualification fixture."""
import json
import time

from probe import HERE, ROOT, PACKAGES, REDIS, docker

BOOT = """import json, os, pathlib, sys
for name, body in json.loads(sys.argv[1]).items():
    path = pathlib.Path(name)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(body)
os.execv(sys.executable, [sys.executable, '-m', 'celery', '-A', 'app.tasks', 'worker',
         '-I', 'supervised_task', '-Q', 'main-queue', '-c', '1', '-P', 'prefork', '-l', 'INFO',
         '--without-gossip', '--without-mingle', '--without-heartbeat'])
"""


def measure(*, create, network, project, producer, stop, wait_broker):
    def fresh_volume(suffix):
        name = project + suffix
        if name in docker("volume", "ls", "--format", "{{.Name}}").splitlines():
            raise RuntimeError("Volume exists")
        return create("volume", name)

    data = fresh_volume("-supervised-broker")
    journal = fresh_volume("-effect-observer")
    reader = create("container", "--network", "none", "--read-only",
                    "--mount", f"type=volume,source={journal},target=/observations,readonly",
                    PACKAGES, "sleep", "infinity")
    docker("start", reader)
    broker = create("container", "--network", network, "--network-alias", "redis", "--restart", "always",
                    "--mount", f"type=volume,source={data},target=/data", REDIS,
                    "redis-server", "--appendonly", "yes", "--appendfsync", "always")
    docker("start", broker)
    wait_broker(broker)
    sources = {f: (ROOT / "backend" / f).read_text() for f in ("app/tasks.py", "app/core/celery_app.py")}
    sources["supervised_task.py"] = (HERE / "supervised_task.py").read_text()
    worker = create("container", "--network", network, "--restart", "always", "--read-only",
                    "--tmpfs", "/tmp", "-w", "/tmp", "--mount",
                    f"type=volume,source={journal},target=/observations", PACKAGES,
                    "python", "-c", BOOT, json.dumps(sources))
    docker("start", worker)

    def logs():
        # Read both Docker streams together. Celery logs normal worker events on stderr.
        import subprocess
        from probe import ENV
        return subprocess.run(["docker", "--context", "colima", "logs", worker], env=ENV, check=True,
                              stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True).stdout

    def observations():
        raw = docker("exec", reader, "sh", "-c",
                     "test ! -e /observations/events.jsonl || cat /observations/events.jsonl")
        return [json.loads(s) for s in raw.splitlines()]

    def wait(check, label, seconds):
        deadline = time.monotonic() + seconds
        while time.monotonic() < deadline:
            if check():
                return
            time.sleep(.2)
        raise RuntimeError("Timed out: " + label)

    def state(cid):
        state = json.loads(docker("inspect", cid))[0]
        return dict(restarts=state["RestartCount"], started=state["State"]["StartedAt"],
                    policy=state["HostConfig"]["RestartPolicy"]["Name"], running=state["State"]["Running"])

    def pending():
        return json.loads(docker("exec", producer, "python", "-c",
                                 "import json; from broker_cases import pending; print(json.dumps(pending()))"))

    wait(lambda: " ready." in logs(), "worker ready", 30)
    time.sleep(10)  # Include a stable first start before the fault.
    initial = state(worker)
    task_id = docker("exec", producer, "python", "-c",
                     "from app.tasks import celery_app; print(celery_app.send_task('app.tasks.supervision_probe').id)")
    wait(lambda: any(r["id"] == task_id for r in observations()), "prefork child entered", 10)
    before = pending()
    assert list(before["unacked"].values()) == [task_id] and before["index"] == 1
    # Only the broker is stopped/started. Docker controls the worker for this entire case.
    stop(broker)
    wait(lambda: "Connection to broker lost" in logs(), "consumer disconnect", 15)
    docker("start", broker)
    wait_broker(broker)
    deadline = time.monotonic() + 155
    while time.monotonic() < deadline:
        rows = observations()
        if state(worker)["restarts"] > initial["restarts"] and logs().count(" ready.") >= 2:
            if any(r["redelivered"] and r["event"] == "effect" for r in rows) and pending()["index"] == 0:
                break
        time.sleep(1)
    after = pending()
    rows = observations()
    assert all(r["id"] == task_id for r in rows)
    log = [s for s in logs().splitlines() if any(v in s for v in
           (" ready.", "Connection to broker lost", "Unrecoverable error", task_id, "Connected to redis://"))]
    return dict(task_id=task_id, initial=initial, final=state(worker), broker=state(broker),
                before=before, after=after, events=rows,
                effect_count=sum(r["event"] == "effect" for r in rows), worker_log=log)
