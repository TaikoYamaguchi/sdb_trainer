"""Reproduce the U5 spec experiment on the reviewed local Colima engine."""
import json
import os
import secrets
import subprocess
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
PACKAGES = "sha256:21050e9295051efe175510cc64cd350d80baf8236ae22d3848f4edd24ec45c4e"
REDIS = "redis:8.12.1@sha256:0bcd6f821eb9c2f05eb90b2442f3dde12785a76d006f57b1c524a2ced486ff96"
ENV = {k: v for k, v in os.environ.items() if k not in ("DOCKER_CONTEXT", "DOCKER_HOST")}
BOOT = """import json, os, pathlib, sys
sources = json.load(sys.stdin)
os.chdir('/tmp')
for name, body in sources.items():
    path = pathlib.Path(name)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(body)
os.execv(sys.executable, [sys.executable, 'probe_runner.py'])
"""


def docker(*args, stdin=None):
    return subprocess.run(["docker", "--context", "colima", *args], env=ENV,
                          input=stdin, text=True, stdout=subprocess.PIPE, check=True).stdout.strip()


def main():
    endpoint = docker("context", "inspect", "colima", "--format", "{{.Endpoints.docker.Host}}")
    if endpoint != "unix://" + str(Path.home() / ".colima/default/docker.sock"):
        raise RuntimeError("Unrecognized Docker endpoint")
    # Stage only two application source files. No app initialization or credentials.
    sources = {f: (ROOT / "backend" / f).read_text() for f in ("app/core/celery_app.py", "app/tasks.py")}
    sources.update({f: (HERE / f).read_text() for f in ("probe_task.py", "probe_runner.py")})
    docker("image", "inspect", PACKAGES, "--format", "{{.Id}}")
    docker("image", "inspect", REDIS, "--format", "{{.Id}}")
    project = "supero-u5-" + secrets.token_hex(8)
    label = "supero.u5.probe=" + project
    volume = project + "-data"
    cleanup = []
    try:
        network = docker("network", "create", "--internal", "--label", label, project)
        cleanup.append(("network", network))
        if volume in docker("volume", "ls", "--format", "{{.Name}}").splitlines():
            raise RuntimeError("Probe volume name in use")
        docker("volume", "create", "--label", label, volume)
        cleanup.append(("volume", volume))
        broker = docker("run", "-d", "--label", label, "--network", network, "--network-alias", "redis",
                        "--mount", f"type=volume,source={volume},target=/data", REDIS,
                        "redis-server", "--appendonly", "yes")
        cleanup.append(("container", broker))
        output = docker("run", "--rm", "-i", "--network", network, "--label", label,
                        "--read-only", "--tmpfs", "/tmp", "--workdir", "/tmp", PACKAGES,
                        "python", "-c", BOOT, stdin=json.dumps(sources))
        result = json.loads(output)
    finally:
        for kind, identity in reversed(cleanup):
            data = json.loads(docker(kind, "inspect", identity))[0]
            labels = data["Config"]["Labels"] if kind == "container" else data["Labels"]
            if labels.get("supero.u5.probe") != project:
                raise RuntimeError("Ownership mismatch, preserving probe resources")
            docker(kind, "rm", *(["-f"] if kind == "container" else []), identity)
    for kind in ("container", "network", "volume"):
        if docker(kind, "ls", *(["-a"] if kind == "container" else []), "-q", "--filter", "label="+label):
            raise RuntimeError("Residual probe resource: " + kind)
    print(json.dumps(dict(project=project, package_image=PACKAGES, broker_image=REDIS,
                          owned_cleanup_verified=True, **result), indent=2))


if __name__ == "__main__":
    main()
