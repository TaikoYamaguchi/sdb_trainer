"""Exercise only a newly created iOS simulator on the synthetic U3 runner."""
import os
from pathlib import Path
import subprocess
import time
import uuid

bundle = "com.tklck.sdbTrainer"
runtime = "com.apple.CoreSimulator.SimRuntime.iOS-27-2"
model = "com.apple.CoreSimulator.SimDeviceType.iPhone-17-Pro"


def sim(*args, env=None, timeout=90):
    start = time.perf_counter()
    outcome = "failed"
    try:
        result = subprocess.run(
            ["xcrun", "simctl", *args], env=env, capture_output=True,
            text=True, timeout=timeout, check=True,
        )
        outcome = "passed"
        return result.stdout.strip()
    finally:
        elapsed = time.perf_counter() - start
        print(f"simctl {args[0]} {outcome} in {elapsed:.1f}s", flush=True)


def probe(device):
    sim("boot", device)
    sim("bootstatus", device, "-b", timeout=240)
    # Installation is setup. The two storage checks retain their own deadlines.
    sim("install", device, "build/ios/iphonesimulator/Runner.app", timeout=420)
    data = Path(sim("get_app_container", device, bundle, "data"))
    if not data.is_absolute() or device not in data.parts:
        raise RuntimeError("Unexpected simulator data directory")
    for phase in ("seed", "recover"):
        marker = data / "tmp" / ("supero-" + phase)
        if marker.exists():
            raise RuntimeError("Unexpected prior receipt")
        sim("launch", device, bundle, env={
            **os.environ, "SIMCTL_CHILD_SUPERO_PHASE": phase,
            "SIMCTL_CHILD_SUPERO_OWNED": device,
        })
        deadline = time.monotonic() + 90
        while time.monotonic() < deadline:
            if marker.exists() and marker.stat().st_size:
                if marker.read_text() != "ok":
                    raise RuntimeError("Storage check failed during " + phase)
                break
            time.sleep(0.25)
        else:
            raise RuntimeError("Missing simulator receipt during " + phase)
        sim("terminate", device, bundle)
        print("Owned simulator Keychain", phase, "passed", flush=True)


def run_owned_probe():
    owned = str(uuid.UUID(sim("create", "U9-" + uuid.uuid4().hex, model, runtime))).upper()
    try:
        probe(owned)
    finally:
        try:
            sim("shutdown", owned)
        finally:
            sim("delete", owned)
            print("Owned simulator deleted", flush=True)


if __name__ == "__main__":
    # recovery.md requires a separate, reviewed capacity decision on a fresh VM.
    # No runner flag or environment variable can grant that authorization.
    raise SystemExit("U9 BLOCKED: simulator capacity evidence and authorization required before creation")
