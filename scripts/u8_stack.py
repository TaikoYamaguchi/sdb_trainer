"""Start and interrogate only the generated U8 Elastic fixture."""

import hashlib
import json
import secrets
import shutil
import subprocess
import time
from pathlib import Path

from u8_fixture import ENV, REPO, Fixture, endpoint, remaining, require

BASE = "a677353cb017402283d96114f6e948ed3d7c4a39"
OLD, BRIDGE, FINAL = "8.14.3", "8.19.26", "9.5.7"
DATA = "/usr/share/elasticsearch/data"
ES_TLS = "/usr/share/elasticsearch/config/tls"
KB_TLS = "/usr/share/kibana/config/tls"
ADMIN = "elastic"
RECOVERY = "supero_recovery"
READER = "supero_reader"
WRITER = "supero_logstash"
HEALTH = "supero_health"
KIBANA = "kibana_system"


def sha(data):
    return hashlib.sha256(data).hexdigest()


def historical(path):
    require(
        path in {"logstash/logstash.conf", "nginx/nginx.conf", "nginx/start.sh"}, "invalid historical input"
    )
    return subprocess.check_output(["git", "show", BASE + ":" + path], cwd=REPO, env=ENV)


def wait(check, description, seconds=240):
    deadline = time.monotonic() + seconds
    while time.monotonic() < deadline:
        if result := check():
            return result
        time.sleep(2)
    raise RuntimeError("timed out: " + description)


class Stack(Fixture):
    def __init__(self, root):
        super().__init__(root)
        self.passwords = {u: secrets.token_hex(24) for u in (ADMIN, RECOVERY, READER, WRITER, HEALTH, KIBANA)}
        self.report = {"project": self.project, "arch": "linux/arm64"}
        self.kibana_keys = {n: secrets.token_hex(32) for n in ("SESSION", "OBJECT", "REPORT")}
        self.stage = ""
        self.store = ""

    def prepare(self):
        self.provision()
        for service in ("elasticsearch", "kibana"):
            (self.directory / service).mkdir()

        def ssl(*args):
            subprocess.run(
                ["openssl", *args],
                cwd=self.directory,
                env=ENV,
                check=True,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            )

        ssl(
            "req",
            "-x509",
            "-newkey",
            "rsa:2048",
            "-nodes",
            "-keyout",
            "root.key",
            "-out",
            "ca.crt",
            "-days",
            "3",
            "-subj",
            "/CN=U8-" + self.token,
            "-addext",
            "basicConstraints=critical,CA:TRUE",
            "-addext",
            "subjectKeyIdentifier=hash",
            "-addext",
            "keyUsage=critical,keyCertSign,cRLSign",
        )
        ssl(
            "req",
            "-x509",
            "-newkey",
            "rsa:2048",
            "-nodes",
            "-keyout",
            "wrong.key",
            "-out",
            "wrong-ca.crt",
            "-days",
            "1",
            "-subj",
            "/CN=unrelated-fixture",
        )
        for service in ("elasticsearch", "kibana"):
            d = self.directory / service
            ssl(
                "req",
                "-newkey",
                "rsa:2048",
                "-nodes",
                "-keyout",
                str(d / "server.key"),
                "-out",
                str(d / "server.csr"),
                "-subj",
                "/CN=" + service,
            )
            (d / "extensions").write_text(
                f"subjectAltName=DNS:{service},DNS:localhost\nextendedKeyUsage=serverAuth\n"
                "basicConstraints=critical,CA:FALSE\nkeyUsage=critical,digitalSignature,keyEncipherment\n"
                "authorityKeyIdentifier=keyid:always\nsubjectKeyIdentifier=hash\n"
            )
            ssl(
                "x509",
                "-req",
                "-in",
                str(d / "server.csr"),
                "-CA",
                "ca.crt",
                "-CAkey",
                "root.key",
                "-CAcreateserial",
                "-out",
                str(d / "server.crt"),
                "-days",
                "3",
                "-extfile",
                str(d / "extensions"),
            )
            (d / "server.key").chmod(0o444)
            shutil.copyfile(self.directory / "ca.crt", d / "ca.crt")
        for path in (
            "logstash/logstash.conf",
            "elasticsearch/start-verified.sh",
            "elasticsearch/CheckCluster.java",
            "nginx/nginx.conf",
            "nginx/start.sh",
        ):
            shutil.copyfile(REPO / path, self.directory / ("product-" + Path(path).name))
        for path in ("nginx/start.sh", "nginx/nginx.conf"):
            (self.directory / ("old-" + Path(path).name)).write_bytes(historical(path))
        old = historical("logstash/logstash.conf").decode()
        old = old.replace(
            '["elasticsearch:9200"]',
            '["https://elasticsearch:9200"]\n    cacert => "/usr/share/logstash/config/ca.crt"',
        )
        old = old.replace('password => "elastic"', 'password => "${SUPERO_FIXTURE_PASSWORD}"')
        (self.directory / "old-pipeline").write_text(old)
        # Preserve the U7 access format and entrypoint. A synthetic local 404 needs no API or SQL.
        (self.directory / "fixture-nginx.conf").write_text(
            "server { listen 80; location / { return 404; } }\n"
        )
        mounts = [
            (v, "/u8/" + v, False) for v in ("logs", "replaylogs", "snapshot", "bridgebackup", "control")
        ]
        self.start(
            "client",
            self.images["elasticsearch", OLD],
            mounts=mounts,
            configs=[("ca.crt", "/u8/ca.crt")],
            user="0",
            entry="/bin/sh",
            args=["-c", "exec sleep infinity"],
        )
        self.execute("client", "chown", "1000:0", "/u8/snapshot", "/u8/bridgebackup", "/u8/control")

    def http(
        self, host, path, body=None, *, method=None, user=ADMIN, checked=True, password=None, trust=True
    ):
        url = endpoint(host, path)
        args = [
            "curl",
            "--silent",
            "--show-error",
            "--noproxy",
            "*",
            "--max-time",
            "25",
            "-w",
            "\n%{http_code}",
        ]
        if host != "nginx":
            if trust:
                args += ["--cacert", "/u8/ca.crt"]
            args += ["-u", user + ":" + (self.passwords[user] if password is None else password)]
        if host == "kibana":
            args += ["-H", "kbn-xsrf: u8"]
            if path.startswith("/internal/search/"):
                args += ["-H", "x-elastic-internal-origin: Kibana", "-H", "elastic-api-version: 1"]
        if body is not None:
            args += ["-H", "Content-Type: application/json", "--data-binary", "@-"]
        if method:
            args += ["-X", method]
        p = self.execute(
            "client", *args, url, data=json.dumps(body).encode() if body is not None else None, check=False
        )
        raw, _, status = p.stdout.rpartition(b"\n")
        status = int(status or 0)
        try:
            result = json.loads(raw)
        except ValueError:
            result = raw.decode(errors="replace")[:180]
        if checked:
            require(
                p.returncode == 0 and 200 <= status < 300,
                f"{host} {path.split('?')[0]} HTTP {status}: {str(result)[:500]}",
            )
            return result
        return status, result

    def es(self, path, body=None, **kwargs):
        return self.http("elasticsearch", path, body, **kwargs)

    def kb(self, path, body=None, **kwargs):
        return self.http("kibana", path, body, **kwargs)

    def start_es(self, version, store, *, admitted=False):
        self.stage, self.store = version, store
        env = {
            "discovery.type": "single-node",
            "xpack.security.enabled": "true",
            "xpack.security.enrollment.enabled": "false",
            "xpack.security.http.ssl.enabled": "true",
            "xpack.security.http.ssl.key": "tls/server.key",
            "xpack.security.http.ssl.certificate": "tls/server.crt",
            "xpack.security.http.ssl.certificate_authorities": "tls/ca.crt",
            "path.repo": "/mnt/snapshots,/mnt/bridge",
            "ES_JAVA_OPTS": "-Xms512m -Xmx512m",
            "ELASTIC_PASSWORD": self.passwords[ADMIN],
            "xpack.ml.enabled": "false",
            "ingest.geoip.downloader.enabled": "false",
        }
        mounts = [
            (store, DATA, False),
            ("snapshot", "/mnt/snapshots", store != "original"),
            ("bridgebackup", "/mnt/bridge", store != "working"),
        ]
        configs = [("elasticsearch", ES_TLS)]
        entry, args = None, []
        if admitted:
            env.update(SUPERO_ES_VOLUME=self.volume(store), SUPERO_ES_HEALTH_PASSWORD=self.passwords[HEALTH])
            mounts.append(("control", "/run/supero-es-admission", True))
            configs.extend(
                [
                    ("product-start-verified.sh", "/run/supero-es-start"),
                    ("product-CheckCluster.java", "/run/CheckCluster.java"),
                ]
            )
            entry, args = "/bin/sh", ["/run/supero-es-start", "eswrapper"]
        self.start(
            "elasticsearch",
            self.images["elasticsearch", version],
            env=env,
            mounts=mounts,
            configs=configs,
            entry=entry,
            args=args,
        )

        def ready():
            status, doc = self.es("/", checked=False)
            return status == 200 and doc["version"]["number"] == version

        wait(ready, f"Elasticsearch {version} {store}")
        self.execute(
            "elasticsearch",
            "/usr/share/elasticsearch/bin/elasticsearch-users",
            "useradd",
            RECOVERY,
            "-p",
            self.passwords[RECOVERY],
            "-r",
            "superuser",
        )
        wait(lambda: self.es("/", user=RECOVERY, checked=False)[0] == 200, "file realm recovery user")
        node = self.es("/")
        self.record_version("elasticsearch", node["version"]["number"])
        return node["cluster_uuid"]

    def record_version(self, product, reported):
        require(reported == self.stage, f"{product} reported {reported}, expected {self.stage}")
        self.report.setdefault("versions", {}).setdefault(self.stage, {})[product] = {
            "version": reported,
            "image": self.images[product, self.stage],
        }

    def accounts(self):
        self.es("/_security/user/kibana_system/_password", {"password": self.passwords[KIBANA]})
        for name, grants, cluster in (
            (WRITER, ["auto_configure", "create_index", "write", "view_index_metadata"], ["monitor"]),
            (READER, ["read", "view_index_metadata"], []),
            (HEALTH, [], ["monitor"]),
        ):
            self.es(
                "/_security/role/" + name,
                {
                    "cluster": cluster,
                    "indices": [{"names": ["nginx-logs-*"], "privileges": grants}] if grants else [],
                },
            )
            self.es(
                "/_security/user/" + name,
                {
                    "password": self.passwords[name],
                    "roles": [name] + (["kibana_admin"] if name == READER else []),
                },
            )

    def start_kb(self):
        env = {
            "ELASTICSEARCH_HOSTS": '["https://elasticsearch:9200"]',
            "ELASTICSEARCH_USERNAME": KIBANA,
            "ELASTICSEARCH_PASSWORD": self.passwords[KIBANA],
            "ELASTICSEARCH_SSL_CERTIFICATEAUTHORITIES": KB_TLS + "/ca.crt",
            "SERVER_SSL_ENABLED": "true",
            "SERVER_SSL_CERTIFICATE": KB_TLS + "/server.crt",
            "SERVER_SSL_KEY": KB_TLS + "/server.key",
            "TELEMETRY_ENABLED": "false",
            "NODE_OPTIONS": "--max-old-space-size=1024",
        }
        env.update(
            XPACK_SECURITY_ENCRYPTIONKEY=self.kibana_keys["SESSION"],
            XPACK_ENCRYPTEDSAVEDOBJECTS_ENCRYPTIONKEY=self.kibana_keys["OBJECT"],
            XPACK_REPORTING_ENCRYPTIONKEY=self.kibana_keys["REPORT"],
        )
        self.start("kibana", self.images["kibana", self.stage], configs=[("kibana", KB_TLS)], env=env)
        wait(lambda: self.kb("/api/status", checked=False)[0] == 200, "Kibana " + self.stage, 360)
        self.record_version("kibana", self.kb("/api/status")["version"]["number"])

    def start_ls(self, legacy=False, queue="queue", fault=None, replay=False):
        env = (
            {
                "LS_JAVA_OPTS": "-Xms256m -Xmx256m",
                "PIPELINE_WORKERS": "1",
                "XPACK_MONITORING_ENABLED": "false",
            }
            if self.stage != FINAL
            else {"LS_JAVA_OPTS": "-Xms256m -Xmx256m", "PIPELINE_WORKERS": "1", "API_HTTP_HOST": "127.0.0.1"}
        )
        env.update(
            {"SUPERO_FIXTURE_PASSWORD": self.passwords[ADMIN]}
            if legacy
            else {
                "SUPERO_LOGSTASH_PASSWORD": self.passwords[WRITER],
                "QUEUE_TYPE": "persisted",
                "QUEUE_CHECKPOINT_WRITES": "1",
                "DEAD_LETTER_QUEUE_ENABLE": "true",
            }
        )
        if fault == "credentials":
            env["SUPERO_LOGSTASH_PASSWORD"] = "incorrect-synthetic"
        ca = "wrong-ca.crt" if fault == "tls" else "ca.crt"
        self.start(
            "logstash",
            self.images["logstash", self.stage],
            env=env,
            configs=[
                (
                    "old-pipeline" if legacy else "product-logstash.conf",
                    "/usr/share/logstash/pipeline/logstash.conf",
                ),
                (ca, "/usr/share/logstash/config/ca.crt"),
            ],
            mounts=[
                ("replaylogs" if replay else "logs", "/var/log/nginx", True),
                (queue, "/usr/share/logstash/data", False),
            ],
        )
        if fault in ("tls", "credentials"):
            return

        def ready():
            require(
                self.verify("container", self.name("logstash"))["State"]["Running"],
                "Logstash exited before readiness",
            )
            p = self.execute(
                "logstash", "curl", "-fsS", "http://127.0.0.1:9600/_node/pipelines/main", check=False
            )
            if p.returncode:
                return False
            product = json.loads(p.stdout)
            self.record_version("logstash", product["version"])
            return "main" in product.get("pipelines", {})

        wait(ready, "Logstash main pipeline " + self.stage)

    def nginx_writer(self, legacy):
        prefix = "old-" if legacy else "product-"
        self.start(
            "nginx",
            self.nginx,
            entry="/bin/sh",
            args=["/run/start-nginx"],
            mounts=[("logs", "/var/log/nginx", False)],
            configs=[
                (prefix + "start.sh", "/run/start-nginx"),
                (prefix + "nginx.conf", "/etc/nginx/nginx.conf"),
                ("fixture-nginx.conf", "/etc/nginx/conf.d/default.conf"),
            ],
        )

    def nginx_event(self, stage):
        path = {
            "legacy": "/fixture/live?omitted=1",
            "target": "/fixture/new?hidden=1",
            "admitted": "/fixture/admitted",
        }[stage]
        record = dict(stage=stage, phase="start", status=None, transport_exit=None, probes=0)
        self.report.setdefault("nginx_events", []).append(record)
        started = time.monotonic()
        try:
            self.nginx_writer(stage == "legacy")
            # Share the original curl budget. A readiness GET would itself be ingested.
            deadline = time.monotonic() + 25
            record["phase"] = "listener"
            while True:
                record["probes"] += 1
                probe = self.execute("nginx", "cat", "/proc/net/tcp", check=False, deadline=deadline)
                require(probe.returncode == 0, "Nginx listener inspection failed")
                # The generated server listens on IPv4 *:80. Linux TCP state 0A is LISTEN.
                rows = (line.split() for line in probe.stdout.splitlines())
                if any(len(row) >= 4 and row[1] == b"00000000:0050" and row[3] == b"0A" for row in rows):
                    break
                time.sleep(min(0.1, remaining(deadline)))

            record["phase"] = "request"
            record["ready_ms"] = round((time.monotonic() - started) * 1000)
            client = self.name("client")
            self.verify("container", client, deadline=deadline)
            budget_ms = int(remaining(deadline) * 1000)
            if not budget_ms:  # curl treats a zero limit as unlimited.
                raise TimeoutError
            response = self.docker(
                "exec", "-i", self.ids[client], "curl", "-q", "--silent", "--noproxy", "*",
                "--max-time", f"{budget_ms / 1000:.3f}", "--output", "/dev/null",
                "--write-out", "%{http_code}", endpoint("nginx", path),
                check=False, timeout=remaining(deadline),
            )
            record["transport_exit"] = response.returncode
            if len(response.stdout) == 3 and response.stdout.isdigit():
                record["status"] = int(response.stdout)
            remaining(deadline)
            require(response.returncode == 0 and record["status"] == 404, f"{stage} Nginx request failed")
            record["phase"] = "stop"
            self.stop("nginx")
            record["phase"] = "complete"
        except (TimeoutError, subprocess.TimeoutExpired):
            record["timeout"] = True
            raise TimeoutError(f"{stage} Nginx {record['phase']} timed out") from None
        finally:
            # On failure the enclosing rehearsal owns teardown and persists this report.
            record["elapsed_ms"] = round((time.monotonic() - started) * 1000)

    def append(self, filename, data):
        require(filename in {"access.log", "access-u8.log"}, "unexpected log")
        self.execute("client", "sh", "-c", 'cat >> "$1"', "sh", "/u8/logs/" + filename, data=data)

    def hits(self):
        self.es("/nginx-logs-*/_refresh", method="POST")
        return self.es("/nginx-logs-*/_search", {"size": 100, "query": {"match_all": {}}})["hits"]["hits"]

    def field_contract(self, index):
        fields = "@timestamp,log.file.path,http.request.method,http.response.status_code,http.response.body.bytes,http.version,url.original,source.address"
        caps = self.es("/" + index + "/_field_caps?fields=" + fields)["fields"]
        wanted = set(fields.split(","))
        require(
            wanted <= set(caps),
            f"historic search fields missing: {sorted(wanted - set(caps))}; returned: {sorted(caps)}",
        )
        return {
            name: {kind: [info["searchable"], info["aggregatable"]] for kind, info in kinds.items()}
            for name, kinds in caps.items()
            if name in wanted
        }

    def view(self, create=False):
        if create:
            self.kb(
                "/api/data_views/data_view",
                {"data_view": {"id": "u8-nginx", "title": "nginx-logs-*", "timeFieldName": "@timestamp"}},
            )
        return self.kb("/api/data_views/data_view/u8-nginx", user=READER)["data_view"]

    def search(self, lower="2000-01-01", upper="2099-01-01", filters=()):
        view = self.view()
        body = {
            "query": {
                "bool": {
                    "filter": [{"range": {view["timeFieldName"]: {"gte": lower, "lt": upper}}}, *filters]
                }
            },
            "size": 100,
        }
        result = self.kb(
            "/internal/search/es",
            {"params": {"index": view["title"], "body": body}, "legacyHitsTotal": False},
            user=READER,
        )
        return result["rawResponse"]["hits"]["hits"]
