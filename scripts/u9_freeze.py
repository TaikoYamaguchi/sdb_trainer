"""Compare the applied graph against public release metadata and query exact-version OSV records."""
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone
import hashlib
import json
from pathlib import Path
import re
import subprocess
from urllib.request import Request, urlopen

ROOT = Path(__file__).resolve().parents[1]
DOC = ROOT / "docs/features/supero-stack-upgrade-u9/evidence"
U0 = ROOT / "docs/features/supero-stack-upgrade-u0/evidence/freeze-v3"


def fetch(url, payload=None):
    data = None if payload is None else json.dumps(payload).encode()
    request = Request(url, data=data, headers={"Content-Type": "application/json", "User-Agent": "supero-u9-qualification"})
    with urlopen(request, timeout=35) as response:
        return json.load(response)


def yaml(path):
    return json.loads(subprocess.check_output(["ruby", "-rjson", "-ryaml", "-e",
        "puts JSON.generate(YAML.safe_load(File.read(ARGV.fetch(0)), permitted_classes: [Symbol]))", str(path)]))


def canonical(name):
    return re.sub("[-_.]+", "-", name).lower()


# The reviewed image receipt also pins transitive versions, ABI and installed file hashes.
PYTHON_RECEIPT_SHA256 = "e327a48b3489c820ac8c2f4d2d0e64da74835adef682d56c7f5263a5020c638c"


def deployed_python():
    path = DOC / "builder-dec16/python-freeze.json"
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != PYTHON_RECEIPT_SHA256:
        raise ValueError("The Python inventory differs from the reviewed image receipt")
    snapshot = json.loads(raw)
    requirements = (ROOT / "backend/requirements.txt").read_bytes()
    dockerfile = (ROOT / "backend/Dockerfile").read_bytes()
    runner = (ROOT / "scripts/u0_baseline.py").read_bytes()
    stages = [line for line in dockerfile.decode().splitlines() if line.upper().startswith("FROM ")]
    inputs = {name: hashlib.sha256((ROOT / "backend" / name).read_bytes()).hexdigest()
              for name in (".dockerignore", "build.lock", "runtime.lock")}
    if (hashlib.sha256(runner).hexdigest() != snapshot["runner_sha256"] or
            hashlib.sha256(requirements).hexdigest() != snapshot["requirements_sha256"] or
            hashlib.sha256(dockerfile).hexdigest() != snapshot["dockerfile_sha256"] or
            inputs != snapshot["build_inputs"] or
            stages != ["FROM " + snapshot["builder_image"] + " AS builder", "FROM " + snapshot["base_image"]]):
        raise ValueError("The Python inventory does not match the current backend build inputs")
    if not re.fullmatch(r"sha256:[0-9a-f]{64}", snapshot["image_id"]):
        raise ValueError("The Python inventory has no immutable image ID")
    installed = {canonical(p["name"]): p["version"] for p in snapshot["distributions"]}
    lines = [item.split("==") for item in snapshot["packages"]]
    frozen = {canonical(name): version for name, version in lines}
    if (len(frozen) != len(lines) or len(installed) != len(snapshot["distributions"]) or
            installed != frozen):
        raise ValueError("The recorded freeze disagrees with the installed distributions")
    for entry in requirements.decode().splitlines():
        line = entry.partition("#")[0].strip()
        if not line:
            continue
        name, version = line.split("==")
        if installed.get(canonical(name)) != version:
            raise ValueError(f"The recorded image does not contain {name}=={version}")
    return installed, {"image_id": snapshot["image_id"], "source": str(path.relative_to(ROOT)),
                       "sha256": hashlib.sha256(raw).hexdigest()}


def main():
    python, python_source = deployed_python()
    lock = yaml(ROOT / "flutter/pubspec.lock")["packages"]
    pods = yaml(ROOT / "flutter/ios/Podfile.lock")
    old = json.loads((U0 / "direct-registry.json").read_text())
    hosted = {n: p["version"] for n, p in lock.items() if p["source"] == "hosted"}
    js = {p["name"]: p["version"] for p in json.loads((U0 / "package-audit.json").read_text())["packages"]
          if p["ecosystem"] == "npm"}
    candidates = {(r["registry"], r["name"]): r["version"] for r in old}
    original = len(candidates)
    for n, p in lock.items():
        if p["source"] == "hosted" and p["dependency"].startswith("direct"):
            candidates.setdefault(("pub", n), None)
    def check(item):
        (registry, name), historical = item
        if registry == "pub":
            url = "https://pub.dev/api/packages/" + name
            info = fetch(url)["latest"]
            current, applied = info["version"], lock.get(name, {}).get("version")
        elif registry == "pypi":
            url = "https://pypi.org/pypi/" + name + "/json"
            info = fetch(url)["info"]
            current, applied = info["version"], python.get(canonical(name))
        else:
            raise ValueError("unknown registry " + registry)
        row = dict(name=name, registry=registry, merged_candidate=historical, published=current,
                   applied=applied, source=url)
        if canonical(name) == "firebase-admin":
            row["httpx_requirement"] = [r for r in info["requires_dist"] if r.lower().startswith("httpx")]
        return row
    with ThreadPoolExecutor(max_workers=8) as pool:
        direct = list(pool.map(check, sorted(candidates.items())))
    assert original == 79
    queries = [{"package": {"ecosystem": eco, "name": n}, "version": v}
               for eco, versions in (("Pub", hosted), ("PyPI", python), ("npm", js)) for n, v in sorted(versions.items())]
    result = fetch("https://api.osv.dev/v1/querybatch", {"queries": queries})["results"]
    assert len(result) == len(queries)
    matches = [{**q, "ids": [v["id"] for v in row.get("vulns", [])]}
               for q, row in zip(queries, result) if row.get("vulns")]
    spec_inputs = ["flutter/pubspec.lock", "flutter/ios/Podfile.lock", "flutter/pubspec.yaml",
                   "flutter/.flutter-version", "backend/Dockerfile", "backend/requirements.txt",
                   "backend/.dockerignore", "backend/build.lock", "backend/runtime.lock",
                   "docker-compose.yml", "docker-compose.dev.yml", "docker-compose.prod.yml",
                   "flutter/android/settings.gradle", "flutter/android/app/build.gradle",
                   "flutter/android/gradle/wrapper/gradle-wrapper.properties",
                   "flutter/android/app/gradle/wrapper/gradle-wrapper.properties"]
    receipt = {"checked_utc": datetime.now(timezone.utc).isoformat(), "original_direct": original, "python_inventory": python_source,
               "direct": direct, "inputs_sha256": {p: hashlib.sha256((ROOT/p).read_bytes()).hexdigest() for p in spec_inputs},
               "pod_install": pods["PODS"], "pod_checksums": pods["SPEC CHECKSUMS"], "cocoapods": pods["COCOAPODS"],
               "queries": queries, "osv_endpoint": "https://api.osv.dev/v1/querybatch", "matches": matches,
               "coverage": "Hosted Pub, installed Python distributions and bundled npm editor libraries. Other ecosystems require separate assessment."}
    (DOC/"freeze.json").write_text(json.dumps(receipt, indent=2, ensure_ascii=False) + "\n")
    print("direct comparisons", len(direct), "OSV queries", len(queries), "with matches", len(matches))


if __name__ == "__main__":
    main()
