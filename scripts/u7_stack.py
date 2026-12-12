"""Qualify the resolved U7 services on a private Colima network with fresh fixture stores."""
import hashlib
import json
import os
from pathlib import Path
import re
import secrets
import shutil
import subprocess
import sys
import time
import urllib.request

import u0_baseline as base
import u6_rehearsal as u6

ROOT = base.ROOT
FEATURE = ROOT / "docs/features/supero-stack-upgrade-u7"
NGINX = "nginx:1.30.9@sha256:b179244a74b5b647730df8d34d15de47fc5bcdc670b698b7a4f5599b0fcff5dc"
PGADMIN = "dpage/pgadmin4:9.20@sha256:be5b963a2c81bef2aef121e88d0258842b9594f096d83eb95ab6b11f071e1077"
REDIS = "redis:8.12.1@sha256:0bcd6f821eb9c2f05eb90b2442f3dde12785a76d006f57b1c524a2ced486ff96"
SERVICES = {"postgres", "redis", "backend", "worker", "nginx", "pgadmin"}
LABEL = "supero.u7.run"
ENV = {key: os.environ[key] for key in ("PATH", "HOME", "LANG") if key in os.environ}
base.ENV = ENV
docker = u6.docker


def require(condition, message):
    if not condition:
        raise RuntimeError(message)


def compose_binary(directory):
    target = directory / "cli-plugins/docker-compose"
    target.parent.mkdir()
    release = json.loads((ROOT / "docs/features/supero-stack-upgrade-u0/evidence/freeze-v3/official-targets.json").read_text())["compose"]["observed"]
    os_name, arch = os.uname().sysname.lower(), os.uname().machine
    name = f"docker-compose-{os_name}-{'aarch64' if arch == 'arm64' else arch}"
    asset = next(item for item in release["assets"] if item["name"] == name)
    source = os.environ.get("SUPERO_COMPOSE_PLUGIN")
    if source:
        shutil.copyfile(source, target)
    else:
        urllib.request.urlretrieve(asset["browser_download_url"], target)
    require("sha256:" + base.digest(target) == asset["digest"], "Compose binary checksum mismatch")
    target.chmod(0o700)
    return ["docker", "--config", str(directory), "--host", "unix://" + str(Path.home()/".colima/default/docker.sock"),
            "compose", "--env-file", "/dev/null"]


def checked(cmd, *, env=ENV, log=None, check=True):
    p = subprocess.run(cmd, cwd=ROOT, env=env, capture_output=True)
    if log:
        log.write_bytes(p.stdout + p.stderr)
    if check and p.returncode:
        raise RuntimeError(f"fixture command exited {p.returncode}; see {log or 'local receipt'}")
    return p


class Fixture:
    def __init__(self, mode, directory, image):
        self.cluster = u6.Cluster(u6.PG19, image)
        self.token = self.cluster.token
        self.project = f"supero_u7_{self.token}"
        self.mode, self.directory, self.image = mode, directory, image
        self.network = self.project + "_net"
        self.stores = {key: self.project + "_" + key for key in
                       ("admission", "images", "videos", "admin", "redis", "logs", "drain")}
        self.allocated = set()
        self.started = False
        self.db_started = False
        self.cli = compose_binary(directory) + ["-p", self.project]
        self.file = directory / "isolated.json"
        self.admin_password = secrets.token_urlsafe(32)
        self.email = "reviewer@example.com"
        self.tls = directory / "tls"
        self.env = dict(ENV, SUPERO_PG19_VOLUME=self.cluster.volume,
                        SUPERO_PG_ADMISSION_VOLUME=self.stores["admission"], POSTGRES_DB=self.cluster.db,
                        POSTGRES_USER=u6.APP, POSTGRES_PASSWORD=u6.PASSWORD,
                        DATABASE_URL=f"postgresql://{u6.APP}:{u6.PASSWORD}@{self.cluster.host}:5432/{self.cluster.db}",
                        SUPERO_IMAGES_VOLUME=self.stores["images"], SUPERO_VIDEOS_VOLUME=self.stores["videos"],
                        SUPERO_PGADMIN_VOLUME=self.stores["admin"], SUPERO_NGINX_TLS="on", SUPERO_TLS_DIR=str(self.tls))
        u6.target(self.token, self.cluster.host, self.cluster.db)

    def render(self):
        args = self.cli + ["-f", "docker-compose.yml", "-f", f"docker-compose.{self.mode}.yml", "config"]
        checked(args + ["--quiet"], env=self.env)
        model = json.loads(checked(args + ["--format", "json"], env=self.env).stdout)
        sources = {"postgres": {"pg19-data": self.cluster.volume, "pg-admission": self.stores["admission"]},
                   "backend": {"image-store": self.stores["images"], "video-store": self.stores["videos"]},
                   "pgadmin": {"admin-store": self.stores["admin"]}}
        volumes = {"nginx-logs": self.stores["logs"], "redis-data": self.stores["redis"]}
        require(model["volumes"]["http-drain"] == {"name": self.project + "_http-drain"}, "foreign coordination volume")
        volumes["http-drain"] = self.stores["drain"]
        for pairs in sources.values():
            for key, name in pairs.items():
                require(model["volumes"][key] == {"name": name, "external": True}, "unexpected source volume")
            volumes.update(pairs)
        services = {s: model["services"][s] for s in SERVICES}
        images = dict(nginx=NGINX, pgadmin=PGADMIN, postgres=u6.PG19, redis=REDIS)
        binds = {"nginx": {"./nginx/start.sh": "/usr/local/bin/supero-nginx", "./nginx/conf.d": "/etc/nginx/conf.d",
                           "./nginx/nginx.conf": "/etc/nginx/nginx.conf", str(self.tls): "/run/supero-tls"},
                 "backend": {"./scripts/start-media.sh": "/usr/local/bin/supero-media"},
                 "pgadmin": {"./pgadmin/start.py": "/usr/local/bin/supero-pgadmin.py"},
                 "postgres": {"./scripts/postgres-drain.sh": "/usr/local/bin/supero-postgres-drain",
                              "./postgres/start-verified.sh": "/usr/local/bin/supero-start-verified"}}
        destinations = {"http-drain": "/run/supero-http-drain", "pg19-data": "/var/lib/postgresql", "pg-admission": "/run/supero-admission",
                        "image-store": "/app/app/images", "video-store": "/app/app/videos", "admin-store": "/var/lib/pgadmin",
                        "nginx-logs": "/var/log/nginx", "redis-data": "/data"}
        inputs = {"nginx": {"SUPERO_NGINX_TLS"}, "pgadmin": {"SUPERO_PGADMIN_VOLUME"},
                  "backend": {"SUPERO_HTTP_DRAIN_PROJECT","DATABASE_URL","PYTHONPATH","SUPERO_IMAGES_VOLUME","SUPERO_VIDEOS_VOLUME"},
                  "worker": {"DATABASE_URL"}, "redis": set(), "postgres": {"POSTGRES_USER","POSTGRES_DB","POSTGRES_PASSWORD",
                          "SUPERO_PG_VOLUME","SUPERO_PG_ADMISSION_VOLUME","PGHOST","SUPERO_HTTP_DRAIN_PROJECT"}}
        for name, service in services.items():
            extra = {"stop_signal","stop_grace_period"} if name == "postgres" else set()
            require(set(service) <= extra | {"image","build","command","entrypoint","environment","networks","healthcheck","depends_on",
                                     "tty","expose","ports","restart","volumes"}, "unexpected service capabilities")
            require(set(service.get("environment", {})) == inputs[name], "unexpected service environment")
            require(set(service["networks"]) == {"supero_net"}, "unexpected service network")
            require(service.get("restart","no") == ("always" if self.mode == "prod" else "no"), "overlay restart mismatch")
            ports = service.pop("ports", [])
            if name in {"nginx","pgadmin"}:
                mapping = {(int(p["published"]),p["target"],p.get("host_ip")) for p in ports}
                expected = ({(28000,80,None),(28443,443,None)} if self.mode == "dev" else {(8000,80,None),(443,443,None)})
                if name == "pgadmin":
                    expected = {(18088 if self.mode=="dev" else 8088,80,"127.0.0.1")}
                require(mapping == expected, "published port contract changed")
            if name in {"backend", "postgres"}:
                require(service["environment"]["SUPERO_HTTP_DRAIN_PROJECT"] == self.project, "coordination project mismatch")
                drains = [m for m in service["volumes"] if m.get("source")=="http-drain"]
                require(len(drains)==1 and bool(drains[0].get("read_only"))==(name=="backend"), "invalid coordination mount")
            if name == "postgres":
                require(service["stop_signal"]=="SIGTERM" and service["stop_grace_period"] in ("1m15s","75s"), "invalid PG stop budget")
                require(service["environment"]["PGHOST"] == "postgres", "unexpected readiness host")
                service["environment"]["PGHOST"] = self.cluster.host
            if name in images:
                require(service["image"] == images[name], "unqualified service image")
            else:
                require(service.pop("build")["context"] == str(ROOT/"backend"), "unexpected build context")
                service["image"] = self.image
                service["environment"].update(SUPERO_TEST_MODE="1", SUPERO_TEST_RUN_ID=self.token)
                require(service["environment"]["DATABASE_URL"] == self.env["DATABASE_URL"], "unexpected DSN")
            keep = []
            allowed = {str((ROOT/path).resolve()):dst for path,dst in binds.get(name,{}).items()}
            for mount in service.get("volumes", []):
                if mount["type"] == "volume":
                    key = mount["source"]
                    require(key in volumes and destinations[key] == mount["target"], "unexpected storage target")
                elif (self.mode == "dev" and name in {"backend","worker"} and
                      (mount["source"],mount["target"].rstrip("/")) in
                      {(str(ROOT/"backend"),"/app"),(str(ROOT/".docker/.ipython"),"/root/.ipython")}):
                    continue
                else:
                    require(mount["type"] == "bind" and allowed.pop(mount["source"], None) == mount["target"]
                            and mount["read_only"], "unexpected bind")
                    src = Path(mount["source"])
                    require(src == src.resolve() and src.exists(), "missing or indirect bind")
                    mount["bind"] = {"create_host_path": False}
                keep.append(mount)
            require(not allowed, "expected bind missing")
            service["volumes"] = keep
            service["networks"] = {"isolated": {"aliases": [self.cluster.host]} if name == "postgres" else {}}
            service["labels"] = {LABEL:self.token}
        standalone = dict(services=services, networks={"isolated":{"name":self.network,"internal":True,"labels":{LABEL:self.token}}},
                          volumes={key:{"external":True,"name":value} for key,value in volumes.items()})
        self.model = standalone
        self.file.write_text(json.dumps(standalone))
        self.compose("config","--quiet")
        return standalone

    def compose(self, *args, check=True):
        return checked(self.cli + ["-f", str(self.file), *args], env=ENV,
                       log=self.directory/"compose-last.log", check=check)

    def store(self, key):
        name = self.stores[key]
        require(key in self.allocated and (base.inspect("volume",name) or {}).get("Labels",{}).get(LABEL) == self.token,
                "store ownership mismatch")
        return name

    def helper(self, key, script, *args, data=None):
        return docker("run","--rm","-i","--network","none","--pull","never","--mount",
                      f"type=volume,src={self.store(key)},dst=/target","--tmpfs","/var/lib/postgresql","--entrypoint","sh",u6.PG19,
                      "-ec",script,"fixture",*args,data=data)

    def bootstrap(self):
        require(base.inspect("network",self.network) is None, "network already exists")
        existing = docker("ps","-aq","--filter",f"label=com.docker.compose.project={self.project}").stdout
        require(not existing.strip(), "project already exists")
        for key,name in self.stores.items():
            require(base.inspect("volume",name) is None, "volume already exists")
            docker("volume","create","--label",f"{LABEL}={self.token}",name)
            self.allocated.add(key)
        self.cluster.start()
        self.db_started = True
        self.cluster.app("alembic","upgrade","head")
        manifest = u6.manifest(self.cluster)
        require("public.temporaryVideo" in manifest["tables"], "missing schema")
        self.cluster.verify()
        control = docker("exec",self.cluster.server,"pg_controldata","/var/lib/postgresql/19/docker").stdout.decode()
        system = re.search(r"Database system identifier:\s+([0-9]+)",control).group(1)
        receipt = "\n".join(["supero-restore-v1","19",system,self.cluster.volume,self.cluster.db,secrets.token_hex(16),
                             hashlib.sha256(json.dumps(manifest,sort_keys=True).encode()).hexdigest(),""]).encode()
        docker("exec","-i",self.cluster.server,"sh","-ec",'umask 077; cat > "$PGDATA/.supero-restore"',data=receipt)
        docker("stop",self.cluster.server)
        require(not base.inspect("container",self.cluster.server)["State"]["Running"], "bootstrap server still active")
        self.helper("admission","cat > /target/sha256",data=hashlib.sha256(receipt).hexdigest().encode()+b"\n")
        for key in ("images","videos"):
            self.helper(key,'printf "%s:%s\\n" "$1" "$2" > /target/.supero-store',key,self.stores[key])
        password_file = self.directory/"bootstrap-password"
        password_file.write_text(self.admin_password)
        password_file.chmod(0o444)  # parent is private; vendor UID must read the bind
        cid = docker("run","-d","--network","none","--pull","never","--label",f"{LABEL}={self.token}",
                     "--mount",f"type=volume,src={self.store('admin')},dst=/var/lib/pgadmin",
                     "--mount",f"type=bind,src={password_file},dst=/run/password,readonly",
                     "-e",f"PGADMIN_DEFAULT_EMAIL={self.email}","-e","PGADMIN_DEFAULT_PASSWORD_FILE=/run/password",PGADMIN).stdout.decode().strip()
        try:
            for _ in range(120):
                if not docker("exec",cid,"wget","-q","-O","/dev/null","http://127.0.0.1/misc/ping",check=False).returncode:
                    break
                time.sleep(.5)
            else:
                raise RuntimeError("offline pgAdmin bootstrap failed")
        finally:
            require(base.inspect("container",cid)["Config"]["Labels"].get(LABEL)==self.token,"bootstrap owner mismatch")
            log = docker("logs",cid)
            leaked = self.admin_password.encode() in log.stdout+log.stderr
            docker("rm","-f",cid)
            password_file.unlink()
            require(not leaked, "bootstrap logged its credential")
        self.helper("admin",'printf "pgadmin:%s\\n" "$1" > /target/.supero-store',self.stores["admin"])

    def cid(self, service):
        require(service in SERVICES, "unknown service")
        cid = self.compose("ps","--all","--quiet",service).stdout.decode().strip()
        obj = base.inspect("container",cid) if re.fullmatch(r"[a-f0-9]{12,64}",cid) else None
        require(obj and obj["Config"]["Labels"].get(LABEL)==self.token and
                obj["Config"]["Labels"].get("com.docker.compose.service")==service and
                not obj["HostConfig"]["PortBindings"] and set(obj["NetworkSettings"]["Networks"])=={self.network}, "service ownership/isolation mismatch")
        config = self.model["services"][service]
        require(obj["Config"]["Image"] == config["image"], "unexpected container image")
        expected = {}
        for mount in config["volumes"]:
            source = mount["source"]
            if mount["type"] == "volume":
                source = self.model["volumes"][source]["name"]
            expected[mount["target"]] = (mount["type"], source, not mount.get("read_only", False))
        actual = {m["Destination"]:(m["Type"], m.get("Name", m["Source"]), m["RW"]) for m in obj["Mounts"]}
        require(actual == expected, "unexpected runtime mount")
        env = dict(v.split("=",1) for v in obj["Config"]["Env"])
        for key, value in config.get("environment",{}).items():
            require(env.get(key) == value, "unexpected runtime environment")
        return cid

    def verify(self):
        net = base.inspect("network",self.network)
        require(net and net["Internal"] and net["Labels"].get(LABEL)==self.token,"network isolation mismatch")
        expected = {self.cid(name) for name in SERVICES}
        require(set(net["Containers"]) <= expected,"foreign network member")
        for key in self.allocated:
            self.store(key)
        u6.ownership(base.inspect("volume",self.cluster.volume),self.token)

    def cleanup(self):
        if self.started:
            self.verify()
            self.compose("down","--timeout","15")
            require(base.inspect("network",self.network) is None,"network remained")
        if self.db_started:
            self.cluster.clear()
        for key in sorted(self.allocated):
            name = self.store(key)
            docker("volume","rm",name)
            require(base.inspect("volume",name) is None,"fixture store remained")

    def start(self):
        self.tls.mkdir()
        checked(["openssl","req","-x509","-newkey","rsa:2048","-noenc","-days","1","-subj","/CN=nginx",
                 "-addext","subjectAltName=DNS:nginx","-keyout",str(self.tls/"privkey.pem"),"-out",str(self.tls/"fullchain.pem")])
        self.render()
        for ref in (NGINX, PGADMIN, REDIS):
            base.local_service_image(ref,self.directory/(ref.split(":")[0].split("/")[-1]+".image"))
        self.bootstrap()
        self.compose("create","--pull","never","--no-build")
        self.started = True
        self.verify()
        self.compose("up","--pull","never","--no-build","--wait","--wait-timeout","150")
        self.verify()


def main():
    if not __debug__:
        sys.exit("assertions required")
    if len(sys.argv) < 2 or sys.argv[1] not in ("pytest","dev","prod"):
        sys.exit("usage: u7_stack.py {dev|prod|pytest [pytest arguments]}")
    base.endpoint()
    directory = base.LOCAL / ("u7-" + secrets.token_hex(6))
    print(directory, flush=True)
    image = u6.prepare(directory)  # verified U6 negatives precede any import, DB or pytest
    if sys.argv[1] == "pytest":
        cluster = u6.Cluster(u6.PG19, image)
        cluster.start()
        try:
            result = cluster.app("python","-m","pytest",*sys.argv[2:],check=False)
            sys.stdout.buffer.write(result.stdout)
            sys.stderr.buffer.write(result.stderr)
        finally:
            cluster.clear()
        return result.returncode
    fixture = Fixture(sys.argv[1],directory,image)
    try:
        fixture.start()
        from u7_checks import exercise
        report = exercise(fixture)
    finally:
        fixture.cleanup()
    report["cleanup"] = "owned containers, internal networks and volumes removed"
    (directory/"result.json").write_text(json.dumps(report,indent=2)+"\n")
    print(directory/"result.json",flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
