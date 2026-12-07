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


def main():
    lock = yaml(ROOT / "flutter/pubspec.lock")["packages"]
    pods = yaml(ROOT / "flutter/ios/Podfile.lock")
    old = json.loads((U0 / "direct-registry.json").read_text())
    pip = dict(item.split("==") for item in json.loads((DOC / "server/python-freeze.json").read_text())["packages"])
    python = {canonical(k): v for k, v in pip.items()}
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
               for eco, versions in (("Pub", hosted), ("PyPI", pip), ("npm", js)) for n, v in sorted(versions.items())]
    result = fetch("https://api.osv.dev/v1/querybatch", {"queries": queries})["results"]
    assert len(result) == len(queries)
    matches = [{**q, "ids": [v["id"] for v in row.get("vulns", [])]}
               for q, row in zip(queries, result) if row.get("vulns")]
    spec_inputs = ["flutter/pubspec.lock", "flutter/ios/Podfile.lock", "flutter/pubspec.yaml",
                   "flutter/.flutter-version", "backend/Dockerfile", "backend/requirements.txt",
                   "docker-compose.yml", "docker-compose.dev.yml", "docker-compose.prod.yml",
                   "flutter/android/settings.gradle", "flutter/android/app/build.gradle",
                   "flutter/android/gradle/wrapper/gradle-wrapper.properties",
                   "flutter/android/app/gradle/wrapper/gradle-wrapper.properties"]
    receipt = {"checked_utc": datetime.now(timezone.utc).isoformat(), "original_direct": original,
               "direct": direct, "inputs_sha256": {p: hashlib.sha256((ROOT/p).read_bytes()).hexdigest() for p in spec_inputs},
               "pod_install": pods["PODS"], "pod_checksums": pods["SPEC CHECKSUMS"], "cocoapods": pods["COCOAPODS"],
               "queries": queries, "osv_endpoint": "https://api.osv.dev/v1/querybatch", "matches": matches,
               "coverage": "Hosted Pub, installed Python distributions and bundled npm editor libraries. Other ecosystems require separate assessment."}
    (DOC/"freeze.json").write_text(json.dumps(receipt, indent=2, ensure_ascii=False) + "\n")
    print("direct comparisons", len(direct), "OSV queries", len(queries), "with matches", len(matches))


if __name__ == "__main__":
    main()
