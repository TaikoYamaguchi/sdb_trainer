"""Hosted-only, one newly created simulator. Never select a default device."""
from contextlib import contextmanager
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import time
import uuid

BUNDLE = "dev.supero.storageprobe"
MODEL = "com.apple.CoreSimulator.SimDeviceType.iPhone-17-Pro"
RUNTIME = "com.apple.CoreSimulator.SimRuntime.iOS-27-2"
APP = Path("shell/build/ios/iphonesimulator/Runner.app")


def require(ok, label):
    if not ok:
        raise RuntimeError(label)


@contextmanager
def stage(name):
    start = time.monotonic()
    outcome = "failed"
    try:
        yield
        outcome = "passed"
    except subprocess.TimeoutExpired:
        outcome = "timeout"
        raise RuntimeError(name + " timed out") from None
    finally:
        print(f"probe {name} {outcome} {time.monotonic()-start:.2f}s", flush=True)


def run(*args, timeout=90, env=None, cwd=None):
    result = subprocess.run(args, capture_output=True, timeout=timeout, env=env, cwd=cwd)
    require(result.returncode == 0, f"command exit {result.returncode}")
    return result.stdout.decode().strip()


def resources():
    free = shutil.disk_usage(".").free
    memory = int(run("sysctl", "-n", "hw.memsize"))
    print("resources", json.dumps(dict(free_bytes=free, ram_bytes=memory,
                                      cpus=os.cpu_count(), load=os.getloadavg())), flush=True)


def sim(*args, **options):
    with stage(args[0]):
        return run("xcrun", "simctl", *args, **options)


def inventory():
    devices = json.loads(sim("list", "devices", "--json"))["devices"]
    found = {}
    for runtime, rows in devices.items():
        for row in rows:
            key = str(uuid.UUID(row["udid"])).upper()
            require(key not in found, "ambiguous inventory")
            found[key] = (runtime, row)
    require(RUNTIME in devices, "missing simulator runtime")
    return found


def check_owner(device, name):
    runtime, row = inventory()[device]
    require(runtime == RUNTIME and row["name"] == name and
            row["deviceTypeIdentifier"] == MODEL, "ownership mismatch")
    return row["state"]


def receipt(marker):
    deadline = time.monotonic() + 90
    while time.monotonic() < deadline:
        if marker.exists() and marker.stat().st_size:
            require(not marker.is_symlink() and marker.read_bytes() == b"ok", "bad receipt")
            return
        time.sleep(0.25)
    raise RuntimeError("missing receipt")


def launches(device):
    raw = Path(sim("get_app_container", device, BUNDLE, "data"))
    data = raw.resolve(strict=True)
    require(raw.is_absolute() and data.parent.name == "Application" and
            data.parts[-6:-1] == (device, "data", "Containers", "Data", "Application"),
            "foreign app container")
    temp = data / "tmp"
    require(temp.is_dir() and not temp.is_symlink(), "unexpected temp directory")
    phases = ("seed", "recover")
    markers = [temp / ("supero-" + phase) for phase in phases]
    require(not any(os.path.lexists(p) for p in markers), "prior receipt")
    seen = set()
    for phase, marker in zip(phases, markers):
        with stage(phase):
            require(not os.path.lexists(marker), "premature receipt")
            env = dict(os.environ, SIMCTL_CHILD_SUPERO_PHASE=phase, SIMCTL_CHILD_SUPERO_OWNED=device)
            result = sim("launch", device, BUNDLE, env=env)
            match = re.fullmatch(re.escape(BUNDLE) + r": ([1-9][0-9]*)", result)
            require(match and match[1] not in seen, "unverified process restart")
            seen.add(match[1])
            receipt(marker)
            sim("terminate", device, BUNDLE)
            print(f"receipt {phase} pid={match[1]} ok", flush=True)


def measure():
    before = inventory()
    name = "U9-" + uuid.uuid4().hex
    device = str(uuid.UUID(sim("create", name, MODEL, RUNTIME))).upper()
    require(device not in before, "preexisting device")
    print("new simulator", device, flush=True)
    try:
        with stage("readiness"):
            require(check_owner(device, name) == "Shutdown", "unexpected initial state")
            sim("boot", device)
            sim("bootstatus", device, timeout=240)
            require(check_owner(device, name) == "Booted", "not ready")
        sim("install", device, str(APP), timeout=420)
        launches(device)
    finally:
        with stage("cleanup"):
            check_owner(device, name)
            try:
                sim("shutdown", device)
                require(check_owner(device, name) == "Shutdown", "shutdown unconfirmed")
            finally:
                check_owner(device, name)
                sim("delete", device)
                require(device not in inventory(), "deletion unconfirmed")


if __name__ == "__main__":
    require(os.environ.get("RUNNER_ENVIRONMENT") == "github-hosted" and
            os.environ.get("GITHUB_RUN_ATTEMPT") == "1", "hosted first attempt only")
    resources()
    with stage("measurement"):
        measure()
