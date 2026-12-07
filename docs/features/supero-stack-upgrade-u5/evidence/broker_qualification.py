"""Run the U5 isolated broker qualification from its issue worktree and print a JSON receipt."""
import base64
import hashlib
import json
import secrets
import subprocess
import sys
import tempfile
import time
from pathlib import Path

from broker_supervision import measure
from probe import HERE, ROOT, PACKAGES, REDIS, docker

OLD_WORKER = "sha256:7722977261a33370e185bdad32897fb04a2a8add7478607ca4db96ec6c6bb7f7"
OLD_REDIS = "redis:7@sha256:6b645a37f49b0546582468706b32e71a8b7fbb5ba4583d0f9e27a8004716b738"
OWNER = "supero.u5.qualification"


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    checked = subprocess.run([sys.executable, str(ROOT / "scripts/u0_negative.py")],
                             cwd=ROOT, capture_output=True, check=True)
    g0 = json.loads(checked.stdout)
    assert g0["passed"] and g0["cases"] == 58 and all(
        not any(row["counters"].values()) for row in g0["results"])
    endpoint = docker("context", "inspect", "colima", "--format", "{{.Endpoints.docker.Host}}")
    if endpoint != "unix://" + str(Path.home() / ".colima/default/docker.sock"):
        raise RuntimeError("Unrecognized Docker endpoint")
    project = "supero-u5-broker-" + secrets.token_hex(12)
    label = OWNER + "=" + project
    images = {}
    for ref in (PACKAGES, OLD_WORKER, REDIS, OLD_REDIS):
        images[ref] = docker("image", "inspect", ref, "--format", "{{.Id}} {{.Os}}/{{.Architecture}}")
        assert images[ref].endswith(" linux/arm64")
    resources = []
    result = dict(project=project, images=images, g0_cases=g0["cases"],
                  g0_output_sha256=hashlib.sha256(checked.stdout).hexdigest())

    def create(kind, *args):
        identity = docker(kind, "create", "--label", label, *args)
        resources.append((kind, identity))
        return identity

    def owned(kind, identity):
        details = json.loads(docker(kind, "inspect", identity))[0]
        labels = details["Config"]["Labels"] if kind == "container" else details["Labels"]
        if labels.get(OWNER) != project:
            raise RuntimeError("Ownership mismatch")

    def runner(image, candidate):
        cid = create("container", "--network", network, "--read-only", "--tmpfs", "/tmp",
                     "-w", "/tmp", image, "sleep", "infinity")
        docker("start", cid)
        files = {f: (ROOT / "backend" / f).read_text() for f in ("app/tasks.py", "app/core/celery_app.py")}
        for f in ("app/__init__.py", "app/core/__init__.py"):
            files[f] = ""
        for f in ["broker_trace.py", "broker_cases.py"] + (["broker_tasks.py"] if candidate else []):
            files[f] = (HERE / f).read_text()
        docker("exec", "-i", cid, "python", "-c",
               "import json,pathlib,sys\nfor n,s in json.load(sys.stdin).items():\n"
               " p=pathlib.Path(n);p.parent.mkdir(parents=True,exist_ok=True);p.write_text(s)",
               stdin=json.dumps(files))
        return cid

    def broker(image, suffix, snapshot=None, aof=False):
        volume = project + "-" + suffix
        if volume in docker("volume", "ls", "--format", "{{.Name}}").splitlines():
            raise RuntimeError("Test volume already exists")
        create("volume", volume)
        command = ["redis-server", "--appendonly", "no"]
        if aof:
            # The first boot imports Redis 7's RDB. Later boots load its AOF.
            command = ["sh", "-ec",
                       "aof=no; test ! -f /data/appendonlydir/appendonly.aof.manifest || aof=yes; "
                       "test ! -e /data/dump.rdb || chown redis:redis /data/dump.rdb; "
                       'exec docker-entrypoint.sh redis-server --appendonly "$aof" --appendfsync always']
        cid = create("container", "--network", network, "--network-alias", "redis", "--mount",
                     f"type=volume,source={volume},target=/data", image, *command)
        if snapshot:
            docker("cp", str(snapshot), cid + ":/data/dump.rdb")
        docker("start", cid)
        try:
            wait_broker(cid)
        except subprocess.CalledProcessError:
            print(docker("logs", cid), file=sys.stderr)
            raise
        if aof:
            assert docker("exec", cid, "redis-cli", "CONFIG", "SET", "appendonly", "yes") == "OK"
            for _ in range(100):
                info = docker("exec", cid, "redis-cli", "--raw", "INFO", "persistence").splitlines()
                if all(line in info for line in ("aof_enabled:1", "aof_rewrite_in_progress:0",
                                                 "aof_last_bgrewrite_status:ok")):
                    break
                time.sleep(.1)
            else:
                raise RuntimeError("AOF initialization failed")
        return cid

    def wait_broker(cid):
        docker("exec", cid, "sh", "-ec",
               'i=0; until [ "$(redis-cli --raw PING)" = PONG ]; do i=$((i+1)); test "$i" -lt 50; sleep .1; done')

    def stage(cid, name, argument=project):
        return json.loads(docker("exec", cid, "python", "broker_cases.py", name, argument))

    def stop(cid):
        owned("container", cid)
        docker("stop", cid)

    try:
        network = create("network", "--internal", project)
        assert docker("network", "inspect", network, "--format", "{{.Internal}}") == "true"
        old = runner(OLD_WORKER, False)
        new = runner(PACKAGES, True)
        scratch = ROOT / ".u0-runtime"
        scratch.mkdir(exist_ok=True)
        with tempfile.TemporaryDirectory(dir=scratch, prefix=project) as folder:
            path = Path(folder)
            original = broker(OLD_REDIS, "pre")
            result["pre_cutover"] = stage(old, "seed")
            stop(original)
            snapshot = path / "before-cutover.rdb"
            docker("cp", original + ":/data/dump.rdb", str(snapshot))
            result["pre_cutover_rdb_sha256"] = sha(snapshot)

            candidate = broker(REDIS, "candidate", snapshot, aof=True)
            marker = docker("exec", candidate, "redis-cli", "--raw", "GET", "fixture-owner")
            assert marker == project, "candidate must load the pre-cutover checkpoint"
            docker("exec", "-d", new, "sh", "-c",
                   'touch /tmp/worker.log; python broker_cases.py candidate "$1" > /tmp/result 2>/tmp/case-error; echo $? > /tmp/status',
                   "qualification", project)

            def barrier(filename, timeout):
                probe = ("import pathlib,time,sys\np=pathlib.Path('/tmp');end=time.monotonic()+int(sys.argv[2])\n"
                         "while not (p/sys.argv[1]).exists():\n"
                         " if (p/'status').exists() or time.monotonic()>end: "
                         "raise RuntimeError((p/'case-error').read_text() + (p/'worker.log').read_text()[-3000:])\n"
                         " time.sleep(.2)")
                docker("exec", new, "python", "-c", probe, filename, str(timeout))

            barrier("restart-request", 60)
            before = json.loads(docker("exec", new, "cat", "/tmp/restart-request"))
            tag, task_id = next(iter(before["unacked"].items()))
            stop(candidate)
            docker("exec", new, "python", "-c",
                   "import pathlib,time\np=pathlib.Path('/tmp/worker.log');end=time.monotonic()+30\n"
                   "while 'Connection to broker lost' not in p.read_text():\n"
                   " assert time.monotonic()<end,p.read_text()[-2000:]\n time.sleep(.1)")
            docker("start", candidate)
            try:
                wait_broker(candidate)
            except subprocess.CalledProcessError:
                print(docker("logs", candidate), file=sys.stderr)
                raise
            aof_setting = docker("exec", candidate, "redis-cli", "--raw", "CONFIG", "GET", "appendonly")
            assert aof_setting.splitlines() == ["appendonly", "yes"]
            raw = docker("exec", candidate, "redis-cli", "--raw", "HGET", "unacked", tag)
            restored_id = json.loads(raw)[0]["headers"]["id"]
            index = int(docker("exec", candidate, "redis-cli", "ZCARD", "unacked_index"))
            assert restored_id == task_id and index == 1
            result["persisted_unacked_after_start"] = dict(tag=tag, id=restored_id, index=index)
            docker("exec", new, "touch", "/tmp/restarted")
            barrier("status", 270)
            status = docker("exec", new, "cat", "/tmp/status")
            if status != "0":
                raise RuntimeError(docker("exec", new, "cat", "/tmp/case-error"))
            result["candidate"] = json.loads(docker("exec", new, "cat", "/tmp/result"))
            envelope = path / "held-envelope.json"
            encoded = docker("exec", new, "base64", "-w0", "/tmp/held-envelope.json")
            envelope.write_bytes(base64.b64decode(encoded, validate=True))
            assert sha(envelope) == result["candidate"]["preserved"]["sha256"]
            stop(candidate)

            restored = broker(OLD_REDIS, "rollback", snapshot)
            copy = path / "restored.rdb"
            docker("cp", restored + ":/data/dump.rdb", str(copy))
            assert sha(copy) == sha(snapshot)
            result["restored_rdb_sha256"] = sha(copy)
            docker("exec", "-i", old, "python", "-c",
                   "import base64,pathlib,sys; pathlib.Path('/tmp/held-envelope.json').write_bytes("
                   "base64.b64decode(sys.stdin.read(),validate=True))", stdin=encoded)
            result["rollback"] = stage(old, "rollback")
            assert result["rollback"]["sha256"] == sha(envelope)
            unknown = stage(new, "incompatible")["id"]
            result["unsafe_mixed_consumer"] = stage(old, "negative", unknown)
            stop(restored)
            result["restart_always"] = measure(create=create, network=network, project=project,
                                               producer=new, stop=stop, wait_broker=wait_broker)
    finally:
        for kind, identity in reversed(resources):
            owned(kind, identity)
            docker(kind, "rm", *(["-f"] if kind == "container" else []), identity)
        for kind in ("container", "volume", "network"):
            if docker(kind, "ls", *(["-a"] if kind == "container" else []), "-q", "--filter", "label="+label):
                raise RuntimeError("Remaining owned resource: " + kind)
    print(json.dumps(dict(owned_cleanup_verified=True, **result), indent=2))


if __name__ == "__main__":
    main()
