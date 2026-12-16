"""Local transport for the U8 synthetic rehearsal. No ambient Docker context or dotenv."""

import json
import os
import re
import secrets
import subprocess
import time
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]
PJ = REPO.parent
LABEL = "supero.u8.run"
ENV = {"PATH": os.environ["PATH"], "LANG": "C"}
PRODUCTS = ("elasticsearch", "kibana", "logstash")
HOSTS = {"elasticsearch": 9200, "kibana": 5601, "nginx": 80}
VOLUMES = {
    "original",
    "working",
    "rollback",
    "bridgecopy",
    "snapshot",
    "bridgebackup",
    "logs",
    "replaylogs",
    "queue",
    "replayqueue",
    "control",
    "empty",
    "wrong",
    "scratch",
}
SERVICES = {*PRODUCTS, "nginx", "client", "maintenance"}


def require(test, message):
    if not test:
        raise ValueError(message)


def remaining(deadline):
    if deadline is None:
        return 150  # Default fixture Docker timeout.
    seconds = deadline - time.monotonic()
    if seconds <= 0:
        raise TimeoutError("fixture deadline expired")
    return seconds


def runtime(root, socket):
    require(
        root.parent == PJ and re.fullmatch(r"[.]u8-[0-9a-f]{8,16}", root.name) and root.resolve() == root,
        "unexpected U8 workspace",
    )
    expected = root / "c/u8/docker.sock"
    require(socket == expected and socket.resolve() == socket, "unexpected U8 socket")
    return "unix://" + str(socket)


def project_name(token):
    require(re.fullmatch("[0-9a-f]{16}", token), "invalid U8 project")
    return "supero_u8_" + token


def resource(project, key, allowed):
    require(re.fullmatch("supero_u8_[0-9a-f]{16}", project) and key in allowed, "invalid fixture resource")
    return project + "_" + key


def endpoint(host, path):
    require(
        host in HOSTS
        and path.startswith("/")
        and not path.startswith("//")
        and not any(c in path for c in "\r\n#"),
        "invalid fixture HTTP target",
    )
    return ("http" if host == "nginx" else "https") + f"://{host}:{HOSTS[host]}" + path


def owned(info, kind, name, token):
    labels = info["Config"]["Labels"] if kind == "container" else info["Labels"]
    require(labels.get(LABEL) == token and info["Name"].lstrip("/") == name, "unexpected resource ownership")


def negative():
    root = PJ / ".u8-00000000"
    socket = root / "c/u8/docker.sock"
    project = project_name("1" * 16)
    probes = [
        (runtime, (PJ / "elsewhere", socket)),
        (runtime, (root, Path("/var/run/docker.sock"))),
        (project_name, ("default",)),
        (resource, ("supero", "logs", VOLUMES)),
        (resource, (project, "esdata", VOLUMES)),
        (resource, (project, "../logs", VOLUMES)),
        (endpoint, ("external", "/")),
        (endpoint, ("elasticsearch", "//elsewhere")),
        (endpoint, ("kibana", "https://elsewhere")),
        (endpoint, ("nginx", "/\r\n")),
        (owned, ({"Name": "log", "Labels": {}}, "volume", "log", "abc")),
        (owned, ({"Name": "wrong", "Labels": {LABEL: "abc"}}, "volume", "log", "abc")),
    ]
    for fn, args in probes:
        try:
            fn(*args)
        except ValueError:
            continue
        raise AssertionError(f"negative case accepted by {fn.__name__}")
    return len(probes)


class Fixture:
    def __init__(self, root):
        self.uri = runtime(root, root / "c/u8/docker.sock")
        require((root / "c/u8/docker.sock").is_socket(), "local fixture VM unavailable")
        self.root = root
        self.token = secrets.token_hex(8)
        self.project = project_name(self.token)
        self.directory = root / "share" / self.project
        require((root / "share").resolve() == root / "share", "unexpected shared directory")
        self.directory.mkdir(mode=0o700)
        self.cli = ["docker", "--config", str(root / "cli"), "--host", self.uri]
        self.network = resource(self.project, "net", {"net"})
        self.label = f"{LABEL}={self.token}"
        self.created = []
        self.ids = {}
        evidence = REPO / "docs/features/supero-stack-upgrade-u8/evidence"
        rows = json.loads((evidence / "registry.json").read_text())["images"]
        self.images = {
            (r["product"], r["tag"]): f"docker.elastic.co/{r['product']}/{r['product']}@{r['index']}"
            for r in rows
            if r["tag"] != "8.14.3"
        }
        # The old Compose ARM images have different OCI config and layers from Elastic's same-version tags.
        for row in json.loads((evidence / "baseline-images.json").read_text()):
            product = row["product"]
            self.images[product, "8.14.3"] = f"arm64v8/{product}@{row['compose_registry']['tag']}"
        self.nginx = "nginx@sha256:b179244a74b5b647730df8d34d15de47fc5bcdc670b698b7a4f5599b0fcff5dc"
        tagged = {ref.replace("@", f":{tag}@") for (_, tag), ref in self.images.items()}
        self.allowed_images = {self.nginx, *self.images.values(), *tagged}

    def docker(self, *args, data=None, check=True, timeout=150):
        p = subprocess.run(
            self.cli + list(args),
            input=data,
            capture_output=True,
            env=ENV,
            cwd=self.directory,
            timeout=timeout,
        )
        if check and p.returncode:
            raise RuntimeError(f"Docker {args[0]} failed ({p.returncode}): {p.stderr.decode()[-800:]}")
        return p

    def inspect(self, kind, name, *, deadline=None):
        p = self.docker(kind, "inspect", name, check=False, timeout=remaining(deadline))
        if p.returncode:
            expected = {
                "volume": f"get {name}: no such volume",
                "container": f"No such container: {name}",
                "network": f"network {name} not found",
            }[kind]
            require(
                p.stderr.decode().strip() == "Error response from daemon: " + expected,
                "resource inspection failed",
            )
            return None
        return json.loads(p.stdout)[0]

    def verify(self, kind, name, *, deadline=None):
        info = self.inspect(kind, name, deadline=deadline)
        require(info is not None, "fixture resource disappeared")
        owned(info, kind, name, self.token)
        if kind == "network":
            require(info["Internal"], "unexpected external network")
            require(
                all(c["Name"] in {self.name(s) for s in SERVICES} for c in info["Containers"].values()),
                "unknown network member",
            )
        if kind == "container":
            require(
                info["Id"] == self.ids[name]
                and not info["HostConfig"]["PortBindings"]
                and not info["HostConfig"]["Privileged"]
                and set(info["NetworkSettings"]["Networks"]) <= {self.network, "none"}
                and info["Config"]["Image"] in self.allowed_images,
                "unexpected fixture container",
            )
            for m in info["Mounts"]:
                if m["Type"] == "volume":
                    require(m["Name"] in {self.volume(k) for k in VOLUMES}, "unexpected mounted volume")
                    self.verify("volume", m["Name"], deadline=deadline)
                else:
                    require(
                        m["Type"] == "bind"
                        and Path(m["Source"]).is_relative_to(self.directory)
                        and not m["RW"],
                        "unexpected fixture bind",
                    )
        return info

    def name(self, service):
        return resource(self.project, service, SERVICES)

    def volume(self, key):
        return resource(self.project, key, VOLUMES)

    def provision(self):
        require(negative() > 0, "preconnection controls failed")
        require(
            self.docker("info", "--format", "{{.Name}} {{.OSType}} {{.Architecture}}").stdout.strip()
            == b"colima-u8 linux aarch64",
            "wrong fixture engine",
        )
        wanted = [("network", self.network)] + [("volume", self.volume(k)) for k in sorted(VOLUMES)]
        require(
            all(self.inspect(k, n) is None for k, n in wanted)
            and all(self.inspect("container", self.name(s)) is None for s in SERVICES),
            "fixture allocation already exists",
        )
        self.docker("network", "create", "--internal", "--label", self.label, self.network)
        self.created.append(wanted[0])
        self.verify(*wanted[0])
        for kind, name in wanted[1:]:
            self.docker("volume", "create", "--label", self.label, name)
            self.created.append((kind, name))
            self.verify(kind, name)

    def start(
        self,
        service,
        image,
        *,
        mounts=(),
        configs=(),
        env=None,
        entry=None,
        args=(),
        user=None,
        offline=False,
    ):
        name = self.name(service)
        require(
            image in self.allowed_images and self.inspect("container", name) is None,
            "unexpected container or image",
        )
        self.verify("network", self.network)
        opts = ["--pull", "never", "--name", name, "--label", self.label]
        opts += ["--network", "none"] if offline else ["--network", self.network, "--network-alias", service]
        for key, dest, readonly in mounts:
            self.verify("volume", self.volume(key))
            opts.extend(
                [
                    "--mount",
                    f"type=volume,source={self.volume(key)},target={dest}"
                    + (",volume-nocopy" if service == "maintenance" else "")
                    + (",readonly" if readonly else ""),
                ]
            )
        for local, dest in configs:
            path = self.directory / local
            require(
                path.resolve() == path
                and path.is_relative_to(self.directory)
                and path.exists()
                and ".env" not in path.parts,
                "unexpected config source",
            )
            opts.extend(["--mount", f"type=bind,source={path},target={dest},readonly"])
        for key, value in (env or {}).items():
            opts += ["-e", f"{key}={value}"]
        if entry:
            opts += ["--entrypoint", entry]
        if user:
            opts += ["--user", user]
        cid = self.docker("create", *opts, image, *args).stdout.decode().strip()
        self.ids[name] = cid
        self.created.append(("container", name))
        self.verify("container", name)
        self.docker("start", cid)
        return cid

    def execute(self, service, *args, data=None, check=True, user=None, deadline=None):
        name = self.name(service)
        self.verify("container", name, deadline=deadline)
        opts = ["-i"] + (["-u", user] if user else [])
        return self.docker(
            "exec", *opts, self.ids[name], *args, data=data, check=check, timeout=remaining(deadline)
        )

    def stop(self, service):
        name = self.name(service)
        self.verify("container", name)
        self.docker("stop", "-t", "60", self.ids[name])
        self.docker("rm", self.ids[name])
        self.created.remove(("container", name))
        del self.ids[name]

    def cleanup(self):
        for kind, name in reversed(self.created.copy()):
            self.verify(kind, name)
            if kind == "container":
                self.docker("rm", "-f", self.ids[name])
            else:
                self.docker(kind, "rm", name)
            self.created.remove((kind, name))
