"""Validate original Compose overlays, then start the admitted ELK services on owned stores."""

import json
import shutil
import subprocess
from u8_fixture import ENV, LABEL, PRODUCTS, REPO, require
from u8_stack import FINAL, HEALTH, KIBANA, WRITER, wait
from u8_recovery import events


def normal_entry(s, expected):
    directory = s.directory / "compose"
    directory.mkdir()
    for src in (
        "docker-compose.yml",
        "docker-compose.prod.yml",
        "docker-compose.dev.yml",
        "logstash/logstash.conf",
        "elasticsearch/start-verified.sh",
        "elasticsearch/CheckCluster.java",
    ):
        dest = directory / src
        dest.parent.mkdir(exist_ok=True)
        shutil.copyfile(REPO / src, dest)
    env = dict(
        ENV,
        SUPERO_PG19_VOLUME=s.project + "_unused_pg",
        SUPERO_PG_ADMISSION_VOLUME=s.project + "_unused_admission",
        SUPERO_ES_VOLUME=s.volume("working"),
        SUPERO_ES_ADMISSION_VOLUME=s.volume("control"),
        SUPERO_ES_TLS_DIR=str(s.directory / "elasticsearch"),
        SUPERO_KIBANA_TLS_DIR=str(s.directory / "kibana"),
        SUPERO_ELK_CA_FILE=str(s.directory / "ca.crt"),
        SUPERO_ES_HEALTH_PASSWORD=s.passwords[HEALTH],
        SUPERO_KIBANA_PASSWORD=s.passwords[KIBANA],
        SUPERO_LOGSTASH_PASSWORD=s.passwords[WRITER],
    )
    for name, key in s.kibana_keys.items():
        env["SUPERO_KIBANA_" + name + "_KEY"] = key

    def compose(args):
        p = subprocess.run(
            s.cli + ["compose", "--env-file", "/dev/null", "-p", s.project] + args,
            cwd=directory,
            env=env,
            capture_output=True,
            timeout=420,
        )
        if p.returncode:
            raise RuntimeError("fixture Compose failed: " + p.stderr.decode()[-1000:])
        return p.stdout

    for mode in ("base", "dev", "prod"):
        files = ["-f", "docker-compose.yml"]
        if mode != "base":
            files += ["-f", "docker-compose." + mode + ".yml"]
        compose(files + ["config", "--quiet"])
        model = json.loads(compose(files + ["config", "--format", "json"]))
        for service in PRODUCTS:
            config = model["services"][service]
            require(
                config["image"] == s.images[service, FINAL].replace("@", ":" + FINAL + "@"), "wrong release"
            )
            require(
                config.get("healthcheck")
                and all(p.get("host_ip") == "127.0.0.1" for p in config.get("ports", [])),
                "unqualified service publication or health",
            )
            if service != "elasticsearch":
                require(
                    config["depends_on"]["elasticsearch"]["condition"] == "service_healthy",
                    "unverified dependency",
                )
    selected = {service: model["services"][service] for service in PRODUCTS}
    volumes = {
        "es9-data": "working",
        "es9-admission": "control",
        "es9-snapshots": "scratch",
        "nginx-logs": "logs",
        "logstash-data": "queue",
    }
    for name, svc in selected.items():
        # Keep the product environment, health, dependencies and entrypoint. Isolate host exposure and memory.
        svc.pop("ports", None)
        svc.pop("restart", None)
        svc["labels"] = {LABEL: s.token}
        svc["container_name"] = s.name(name)
        if name == "elasticsearch":
            svc["environment"]["ES_JAVA_OPTS"] = "-Xms512m -Xmx512m"
        if name == "logstash":
            svc["environment"].update(LS_JAVA_OPTS="-Xms256m -Xmx256m", PIPELINE_WORKERS="1")
        if name == "kibana":
            svc["environment"].update(NODE_OPTIONS="--max-old-space-size=1024", TELEMETRY_ENABLED="false")
        require(
            set(svc["networks"]) == {"supero_net"} and not svc.get("privileged"),
            "unexpected network/privilege",
        )
        for mount in svc["volumes"]:
            if mount["type"] == "volume":
                s.verify("volume", s.volume(volumes[mount["source"]]))
            else:
                from pathlib import Path

                path = Path(mount["source"])
                require(
                    mount["type"] == "bind"
                    and mount["read_only"]
                    and path.resolve() == path
                    and path.is_relative_to(s.directory)
                    and path.exists(),
                    "unexpected product bind",
                )
    require(all(s.inspect("container", s.name(n)) is None for n in PRODUCTS), "Compose name already in use")
    s.verify("network", s.network)
    model = {
        "services": selected,
        "volumes": {key: {"external": True, "name": s.volume(v)} for key, v in volumes.items()},
        "networks": {"supero_net": {"external": True, "name": s.network}},
    }
    fixture = directory / "fixture.json"
    fixture.write_text(json.dumps(model))
    fixture.chmod(0o600)
    args = ["-f", str(fixture)]
    try:
        compose(args + ["create", "--no-build", "--pull", "never"])
    finally:
        for service in ("elasticsearch", "kibana", "logstash"):
            name = s.name(service)
            info = s.inspect("container", name)
            if info is not None:
                require(info["Config"]["Labels"].get(LABEL) == s.token, "foreign Compose container")
                s.ids[name] = info["Id"]
                s.created.append(("container", name))
                s.verify("container", name)
    compose(
        args
        + ["up", "-d", "--no-build", "--no-recreate", "--pull", "never", "--wait", "--wait-timeout", "270"]
    )
    for service in PRODUCTS:
        require(
            s.verify("container", s.name(service))["State"]["Health"]["Status"] == "healthy",
            "unhealthy service",
        )
    require(events(s.search()) == events(expected), "admitted ordinary stack changed restored records")
    s.nginx_writer(False)
    require(s.http("nginx", "/fixture/admitted", checked=False)[0] == 404, "admitted request failed")
    s.stop("nginx")
    wait(lambda: len(s.search()) == len(expected) + 1, "post-admission Nginx event in Kibana")
    visible = s.search()
    require(
        len(visible) == len(expected) + 1
        and len([h for h in visible if h["_source"]["url"]["original"] == "/fixture/admitted"]) == 1,
        "post-admission Kibana search mismatch",
    )
    s.report["normal_compose"] = {
        "rendered": ["base", "dev", "prod"],
        "runtime_source": "prod",
        "health": list(PRODUCTS),
        "published_ports": [],
        "visible": len(visible),
        "post_admission": "/fixture/admitted",
    }
