"""Hosted-only, one newly created simulator. Never select a default device."""
from contextlib import contextmanager
import json
import math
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


def inventory(timeout=90):
    def unique(pairs):
        fields = dict(pairs)
        require(len(fields) == len(pairs), "duplicate inventory field")
        return fields

    raw = sim("list", "devices", "--json", timeout=timeout)
    devices = json.loads(raw, object_pairs_hook=unique)["devices"]
    require(isinstance(devices, dict) and RUNTIME in devices, "missing simulator runtime")
    found = {}
    for runtime, rows in devices.items():
        require(isinstance(rows, list), "invalid inventory")
        for row in rows:
            key = str(uuid.UUID(row["udid"])).upper()
            require(key not in found, "ambiguous inventory")
            found[key] = (runtime, row)
    return found


def window(start, limit, deadline):
    remaining = min(start + limit, deadline) - time.monotonic()
    require(remaining > 0, "health deadline")
    return remaining


class InvalidCPU(RuntimeError):
    """Only fixed, non-sensitive aggregate failure codes."""


def cpu_idle(output):
    # Darwin top's globalstats.c prints the two integers without zero padding.
    # A suffix .7 means seven hundredths. Require its canonical spelling.
    number = r"((?:0|[1-9][0-9]{0,2})\.(?:0|[1-9][0-9]?))%"
    pattern = rf"CPU usage: {number} user, {number} sys, {number} idle"
    lines = [line for line in output.splitlines() if line.lstrip().startswith("CPU usage")]
    if len(lines) != 2:
        raise InvalidCPU("interval-count")
    for line in lines:
        match = re.fullmatch(pattern, line.rstrip(" "))
        if not match:
            raise InvalidCPU("format")
        values = []
        for field in match.groups():
            whole, part = field.split(".")
            values.append(100 * int(whole) + int(part))
        if max(values) > 10000:
            raise InvalidCPU("range")
        # Three truncated shares lose strictly less than three hundredths.
        if not 9998 <= sum(values) <= 10000:
            raise InvalidCPU("total")
    return values[2]  # Only the second aggregate measures the requested interval.


def sample(deadline):
    start = time.monotonic()
    with stage("cpu"):
        reason = "timing"
        try:
            timeout = window(start, 10, deadline)
            reason = "command"
            output = run("/usr/bin/top", "-l", "2", "-s", "5", "-n", "0",
                         env=dict(os.environ, LC_ALL="C"), timeout=timeout)
            idle = cpu_idle(output)
            reason = "timing"
            require(time.monotonic() - start >= 5, "short CPU interval")
            window(start, 10, deadline)
            reason = "capacity"
            cpus, load = os.cpu_count(), os.getloadavg()[0]
            require(type(cpus) is int and cpus >= 3 and math.isfinite(load) and load >= 0,
                    "invalid capacity")
        except Exception as exc:
            if isinstance(exc, InvalidCPU):
                reason = str(exc)
            elif isinstance(exc, subprocess.TimeoutExpired):
                reason = "timeout"
            elif isinstance(exc, UnicodeDecodeError):
                reason = "decode"
            print("cpu failure", reason, flush=True)
            raise
    with stage("pressure"):
        check = time.monotonic()
        level = run("/usr/sbin/sysctl", "-n", "kern.memorystatus_vm_pressure_level",
                    timeout=window(check, 3, deadline))
        window(check, 3, deadline)
        require(level in ("1", "2", "4"), "invalid pressure")
    with stage("disk"):
        spaces = [shutil.disk_usage(path).free for path in (".", Path.home())]
        require(all(type(n) is int and n >= 0 for n in spaces), "invalid disk sample")
    return dict(cpus=cpus, idle_hundredths=idle, load1=load, pressure=int(level), free_min=min(spaces))


def preflight():
    deadline = time.monotonic() + 180
    streak = 0
    for index in range(1, 31):
        start = time.monotonic()
        metrics = sample(deadline)
        idle = metrics.pop("idle_hundredths")
        metrics["idle_pct"] = idle / 100
        ready = (idle >= 4000 and metrics["load1"] <= 1.5 * metrics["cpus"]
                 and metrics["pressure"] == 1 and metrics["free_min"] >= 16 * 2**30)
        if ready:
            check = time.monotonic()
            try:
                before = inventory(timeout=window(check, 5, deadline))
                window(check, 5, deadline)
            except Exception:
                print("health", json.dumps(dict(metrics, sample=index, inventory="blocked",
                                                seconds=round(time.monotonic() - start, 3))), flush=True)
                raise
            streak += 1
        else:
            streak = 0
        print("health", json.dumps(dict(metrics, sample=index, streak=streak,
                                        seconds=round(time.monotonic() - start, 3))), flush=True)
        require(time.monotonic() < deadline, "health deadline")
        if streak == 3:
            return before
    raise RuntimeError("insufficient sustained headroom")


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
    with stage("admission"):
        before = preflight()
    name = "U9-" + uuid.uuid4().hex
    device = str(uuid.UUID(sim("create", name, MODEL, RUNTIME))).upper()
    require(device not in before, "preexisting device")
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
    try:
        with stage("measurement"):
            measure()
    except Exception:
        # Exceptions can contain identifiers, command arguments or raw device data.
        raise SystemExit("measurement blocked") from None
