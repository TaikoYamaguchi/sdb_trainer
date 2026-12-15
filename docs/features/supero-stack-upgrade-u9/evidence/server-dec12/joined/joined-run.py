import sys
from pathlib import Path
sys.path.insert(0,str(Path.cwd()/"scripts"))
PIN='sha256:2dabc50a9c051396d8743f8083c9e1258dca8b366722cdf33391ee65e1e4e8e8'
"""Run the supported ELK restore and the nine-service startup on a private U8 VM."""
import argparse
from contextlib import ExitStack
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import time
from unittest.mock import patch

import u0_baseline as base
import u6_rehearsal as pg
import u7_stack as web
from u8_fixture import ENV, PRODUCTS, REPO, negative, require, runtime
from u8_rehearsal import legacy
from u8_recovery import upgrade
from u8_stack import READER, Stack
from u8_target import qualify

SERVICES = web.SERVICES | set(PRODUCTS)
BIND_FILES = (
    "docker-compose.yml", "docker-compose.prod.yml", "postgres/start-verified.sh",
    "scripts/postgres-drain.sh", "scripts/start-media.sh", "pgadmin/start.py",
    "nginx/start.sh", "nginx/nginx.conf", "nginx/conf.d/default.conf",
)


def engine(stack):
    uri = runtime(stack.root, stack.root / "c/u8/docker.sock")
    require(stack.cli == ["docker", "--config", str(stack.root / "cli"), "--host", uri],
            "unexpected Docker transport")
    require(stack.docker("info", "--format", "{{.Name}} {{.OSType}} {{.Architecture}}").stdout.strip()
            == b"colima-u8 linux aarch64", "unexpected engine")


def members(actual, expected):
    require(set(actual) <= set(expected), "foreign integration network member")


def negative_controls():
    pg.negatives()
    require(negative() == 12, "missing ELK refusal")
    try:
        members({"foreign"}, {"fixture"})
    except ValueError:
        pass
    else:
        raise AssertionError("unexpected member admitted")


class Joined(web.Fixture):
    def __init__(self, stack, directory, image, receiver):
        super().__init__("prod", directory, image)
        self.stack = stack
        self.receiver = receiver
        self.ids = {}
        self.network_id = None

    def stage(self):
        self.tls.mkdir()
        web.checked(["openssl", "req", "-x509", "-newkey", "rsa:2048", "-noenc", "-days", "1",
                     "-subj", "/CN=nginx", "-addext", "subjectAltName=DNS:nginx",
                     "-keyout", str(self.tls / "privkey.pem"), "-out", str(self.tls / "fullchain.pem")])
        self.render()
        self.bootstrap()
        src = self.stack.directory / "compose/fixture.json"
        elk = json.loads(src.read_text())
        require(set(elk["services"]) == set(PRODUCTS), "incomplete ELK fixture")
        context = self.directory / "build/context"
        hook = self.directory / "worker-observer"
        hook.mkdir()
        (hook / "u9_receiver.py").write_bytes(self.receiver)
        (hook / "sitecustomize.py").write_text("import u9_receiver\n")
        worker = self.model["services"]["worker"]
        worker["environment"].update(U9_WORKER_OBSERVER="1", PYTHONPATH="/u9-observer:/app")
        worker["volumes"].append({"type": "bind", "source": str(hook), "target": "/u9-observer",
                                  "read_only": True, "bind": {"create_host_path": False}})
        for name in ("backend", "worker"):
            service = self.model["services"][name]
            service["image"] = PIN
        for name, service in elk["services"].items():
            require(self.stack.inspect("container", self.stack.name(name)) is None, "prior writer still present")
            require(not service.get("ports"), "published ELK port")
            service.pop("container_name")
            service["networks"] = {"isolated": {}}
            service["labels"] = {web.LABEL: self.token}
            self.model["services"][name] = service
        for key, binding in elk["volumes"].items():
            self.stack.verify("volume", binding["name"])
            if key != "nginx-logs":
                require(key not in self.model["volumes"], "volume key collision")
                self.model["volumes"][key] = binding
        require(set(self.model["services"]) == SERVICES and len(SERVICES) == 9, "incorrect joined services")
        self.file.write_text(json.dumps(self.model))
        self.file.chmod(0o600)
        self.compose("config", "--quiet")

    def discover(self):
        net = base.inspect("network", self.network)
        if net is not None:
            require(net["Internal"] and net["Labels"].get(web.LABEL) == self.token, "network owner changed")
            require(self.network_id in (None, net["Id"]), "network replaced")
            self.network_id = net["Id"]
        listing = pg.docker("ps", "-aq", "--no-trunc", "--filter", "label=com.docker.compose.project=" + self.project)
        for raw in listing.stdout.decode().splitlines():
            obj = base.inspect("container", raw)
            labels = obj["Config"]["Labels"]
            name = labels.get("com.docker.compose.service")
            require(name in SERVICES and labels.get(web.LABEL) == self.token, "unexpected container owner")
            require(self.ids.get(name, raw) == raw and raw == obj["Id"], "container replaced")
            require(not obj["HostConfig"].get("Privileged") and not obj["HostConfig"]["PortBindings"]
                    and set(obj["NetworkSettings"]["Networks"]) <= {self.network}, "container exposure")
            cfg = self.model["services"][name]
            require(obj["Config"]["Image"] == cfg["image"], "container image mismatch")
            expected = {m["target"]: (m["type"], self.model["volumes"][m["source"]]["name"]
                        if m["type"] == "volume" else m["source"], not m.get("read_only", False))
                        for m in cfg["volumes"]}
            actual = {m["Destination"]: (m["Type"], m.get("Name", m["Source"]), m["RW"]) for m in obj["Mounts"]}
            require(expected == actual, "unexpected integration mount")
            self.ids[name] = raw
        if net is not None:
            members(net["Containers"], self.ids.values())

    def launch(self, receipt):
        for stage, limit, names in (("postgres", 120, ["postgres"]), ("full", 240, [])):
            start = time.monotonic()
            build_flag = "--no-build"
            result = self.compose("up", "-d", build_flag, "--pull", "never", "--wait",
                                  "--wait-timeout", str(limit), *names, check=False)
            receipt[stage] = {"wait_budget_seconds": limit, "elapsed_seconds": round(time.monotonic() - start, 3),
                              "exit": result.returncode, "within_budget": time.monotonic() - start <= limit}
            self.discover()
            receipt["health"] = {n: base.inspect("container", cid)["State"].get("Health", {}).get("Status")
                                 for n, cid in sorted(self.ids.items())}
            require(result.returncode == 0, stage + " startup failed")
            require(receipt[stage]["within_budget"], stage + " startup exceeded the wall-clock budget")
        require(set(self.ids) == SERVICES, "missing participant")
        require(set(receipt["health"].values()) == {"healthy"}, "incomplete service health")

    def release(self):
        self.discover()
        for cid in reversed(list(self.ids.values())):
            obj = base.inspect("container", cid)
            require(obj and obj["Id"] == cid and obj["Config"]["Labels"].get(web.LABEL) == self.token,
                    "cleanup identity mismatch")
            pg.docker("rm", "-f", cid)
        if self.network_id:
            net = base.inspect("network", self.network)
            require(net and net["Id"] == self.network_id and not net["Containers"]
                    and net["Labels"].get(web.LABEL) == self.token, "refusing network cleanup")
            pg.docker("network", "rm", self.network_id)
        self.cleanup()
        # An interrupted Cluster.start can allocate a subset before db_started becomes true.
        # Preserve any remnant whose full ownership has not been established.
        for label in (pg.LABEL, web.LABEL):
            for kind in ("container", "volume", "network"):
                args = ["-aq"] if kind == "container" else ["-q"]
                remaining = pg.docker(kind, "ls", *args, "--filter", f"label={label}={self.token}")
                require(not remaining.stdout.strip(), f"preserved partial {kind} allocation ({label})")


def joined(stack, receipt, payloads):
    for name in PRODUCTS:
        stack.stop(name)
    stage = stack.directory / "server"
    stage.mkdir()
    for filename in BIND_FILES:
        dest = stage / filename
        dest.parent.mkdir(exist_ok=True, parents=True)
        shutil.copyfile(REPO / filename, dest)
    (stage / "backend").mkdir()
    # Scope the older fixtures' CLI and bind root to this already validated VM for this process.
    with ExitStack() as context:
        for obj, key, value in ((base, "DOCKER", stack.cli), (base, "endpoint", lambda: engine(stack)),
                                (web, "ROOT", stage), (web, "compose_binary", lambda _: stack.cli +
                                 ["compose", "--env-file", "/dev/null"])):
            context.enter_context(patch.object(obj, key, value))
        for ref in (web.NGINX, web.PGADMIN, web.REDIS):
            base.local_service_image(ref, stage / (ref.split("@")[0].replace("/", "-") + ".image"))
        image = PIN
        (stage / "build").mkdir()
        base.stage(stage / "build/context")
        shutil.copyfile(REPO / "backend/alembic.ini", stage / "build/context/alembic.ini")
        build = stage / "build/context"
        files = {str(p.relative_to(build)): hashlib.sha256(p.read_bytes()).hexdigest()
                 for p in sorted(build.rglob("*")) if p.is_file()}
        receipt["build_context_sha256"] = hashlib.sha256(json.dumps(files, sort_keys=True).encode()).hexdigest()
        receipt["comment_query_sha256"] = files["app/db/crud_comment.py"]
        f = Joined(stack, stage, image, payloads["u9_receiver.py"])
        receipt["project"] = f.project
        try:
            f.stage()
            require(receipt["build_context_sha256"]=="03c30a15d45b8cc6322fc8adc4b5cb767c56c3bf9e60969f95580f6efe358c1d","wrong source")
            f.launch(receipt)
            services={}
            for name,cid in f.ids.items():
                c=base.inspect("container",cid)
                services[name]=dict(id=cid,image=c["Image"],health=c["State"]["Health"]["Status"],networks=list(c["NetworkSettings"]["Networks"]),ports=c["HostConfig"]["PortBindings"],privileged=c["HostConfig"]["Privileged"],mounts=[[m.get("Name"),m["Destination"],m["RW"]] for m in c["Mounts"] if m["Type"]=="volume"])
            net=base.inspect("network",f.network)
            require(set(net["Containers"])==set(f.ids.values()) and net["Internal"],"wrong network")
            require(services["worker"]["image"]==services["backend"]["image"]==PIN,"incorrect live images")
            receipt["observed"]=dict(services=services,network=f.network,internal=net["Internal"],members=sorted(net["Containers"]),network_id=net["Id"])
            pg.docker("exec", "-d", f.ids["worker"], "python", "/u9-observer/u9_receiver.py")
            for _ in range(50):
                if pg.docker("exec", f.ids["worker"], "test", "-f", "/tmp/u9-accepts.jsonl", check=False).returncode == 0:
                    break
                time.sleep(.2)
            else:
                raise RuntimeError("worker-local observer did not start")
            probe = payloads["u9_client.py"]
            variables = {"U9_API_CA": (f.tls / "fullchain.pem").read_text(),
                         "U9_ELK_CA": (stack.directory / "ca.crt").read_text(),
                         "U9_READER": stack.passwords[READER]}
            args = [part for k, v in variables.items() for part in ("-e", k + "=" + v)]
            result = pg.docker("exec", "-i", *args, f.ids["backend"], "python", "-", data=probe, check=False)
            (stage / "probe-private.log").write_bytes(result.stderr)
            receipt["media_search_exit"] = result.returncode
            receipt["journey"] = json.loads(result.stdout) if result.returncode == 0 else {}
            pushes = payloads["u9_notifications.py"]
            outcome = pg.docker("exec", "-i", *args, f.ids["backend"], "python", "-", data=pushes, check=False)
            (stage / "push-probe-private.log").write_bytes(outcome.stderr)
            receipt["notifications_exit"] = outcome.returncode
            require(outcome.returncode == 0, "integrated producer/worker probe failed")
            receipt["journey"]["notifications"] = json.loads(outcome.stdout)
            lines = pg.docker("exec", f.ids["worker"], "cat", "/tmp/u9-accepts.jsonl").stdout.splitlines()
            accepted = [json.loads(line)["token"] for line in lines if json.loads(line)["accepted"]]
            receipt["journal"]=dict(worker=f.ids["worker"],rows=[json.loads(x) for x in lines])
            wanted = [item["destination"] for item in receipt["journey"]["notifications"]["intents"]]
            require(len(accepted) == 3 and sorted(accepted) == sorted(wanted), "receiver effects differed")
            receipt["journey"]["receiver_accepts"] = len(accepted)
            require(receipt["journey"]["notifications"]["detail_match"], "per-history comment read failed")
            require(result.returncode == 0, "integrated HTTP/worker/search probe failed")
        finally:
            f.release()
            receipt["server_cleanup"] = "removed and ownership checked"


def main(root):
    negative_controls()
    stack = Stack(root)
    engine(stack)
    plugin = root / "cli/cli-plugins/docker-compose"
    assets = json.loads((REPO / "docs/features/supero-stack-upgrade-u0/evidence/freeze-v3/official-targets.json"
                         ).read_text())["compose"]["observed"]["assets"]
    require(any(a["name"] == "docker-compose-darwin-aarch64" and a["digest"] ==
                "sha256:" + hashlib.sha256(plugin.read_bytes()).hexdigest() for a in assets), "Compose digest")
    source = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=REPO, text=True).strip()
    payloads = {name: subprocess.check_output(["git", "show", f"{source}:scripts/{name}"], cwd=REPO)
                for name in ("u9_client.py", "u9_notifications.py", "u9_receiver.py")}
    result = {"source": source, "payload_sha256": {n: hashlib.sha256(b).hexdigest() for n, b in payloads.items()},
              "elk": stack.report, "joined": {}}
    try:
        print("ELK baseline and restore", stack.project, flush=True)
        stack.prepare()
        cut, hits = legacy(stack)
        original, bridge, cluster = upgrade(stack, cut, hits)
        qualify(stack, cut, hits, original, bridge, cluster)
        print("Nine-service startup", flush=True)
        joined(stack, result["joined"], payloads)
    finally:
        try:
            stack.cleanup()
        finally:
            (stack.directory / "receipt.json").write_text(json.dumps(result, indent=2) + "\n")
            print(stack.directory / "receipt.json", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("workspace", type=Path)
    args = parser.parse_args()
    require(__debug__, "assertions required")
    main(args.workspace)
