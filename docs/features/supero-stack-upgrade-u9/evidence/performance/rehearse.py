"""Use the registered U0 fixture and U9 projections on the reviewed local Colima endpoint."""
import hashlib
import json
import math
import os
from pathlib import Path
import subprocess
import sys
import time

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[4]
BASE = REPO.parent / "sdb_trainer-issue-5"
OLD = "0568da14efab0c96c48b194e28f2eca9259cf93d"
NEW = "4d8c1d06775e44975a36cb0940be507ddfe38e85"
sys.path.insert(0, str(REPO / "scripts"))
import u6_rehearsal as u6
import u0_baseline as base

base.ENV = {k: os.environ[k] for k in ("PATH", "HOME", "LANG") if k in os.environ}


def check(cmd, cwd):
    return subprocess.check_output(cmd, cwd=cwd, env={**base.ENV, "PYTHONDONTWRITEBYTECODE":"1"})


def save(obj, path):
    path.write_text(json.dumps(obj, indent=2) + "\n")


def image_files(image, expected, recipe):
    # Verify baked regular files by exact digests. Print no source or environment values.
    hashes = {k:v for k,v in expected.items() if k != recipe}
    verifier = """import hashlib,json,sys
from pathlib import Path
a=json.load(sys.stdin)
for name,value in a.items():
 p=Path('/app')/name
 assert not p.is_symlink() and p.is_file() and hashlib.sha256(p.read_bytes()).hexdigest()==value, name
extra={str(p.relative_to('/app')) for p in Path('/app').rglob('*') if p.is_file() and '__pycache__' not in p.parts}-set(a)-{'Dockerfile'}
assert not extra, sorted(extra)
print(len(a))
"""
    out = u6.docker("run", "--rm", "-i", "--network", "none", "--pull", "never", "--entrypoint",
                    "python", image, "-c", verifier, data=json.dumps(hashes).encode())
    return int(out.stdout)


def main(work):
    if not __debug__ or not work.is_relative_to(REPO.parent / "scratch") or work.resolve() != work:
        raise ValueError("Expected an empty, direct PJ scratch output directory")
    work.mkdir(mode=0o700, exist_ok=True)
    if list(work.iterdir()):
        raise ValueError("Expected empty scratch output")
    for source, revision, paths in [(BASE, OLD, ["backend", "scripts/u0_negative.py"]),
                                     (REPO, NEW, ["backend", "scripts/u0_baseline.py", "scripts/u6_rehearsal.py",
                                                   "scripts/u8_rehearsal.py", "scripts/u0_negative.py"])]:
        check(["git", "diff", "--quiet", revision, "--", *paths], source)
    old_negative = json.loads(check([sys.executable, "-B", "scripts/u0_negative.py"], BASE))
    save(old_negative, work / "old-negative.json")
    u6.negatives()
    check([sys.executable, "-B", "scripts/u8_rehearsal.py", "negative"], REPO)
    engine = base.endpoint()
    local = u6.docker("info", "--format", "{{.NCPU}} {{.MemTotal}} {{.ID}}").stdout.decode().split()
    if int(local[0]) < 4 or engine["Arch"] != "arm64":
        raise ValueError("Expected reviewed local Linux ARM64 engine and four CPUs")
    evidence = REPO / "docs/features/supero-stack-upgrade-u0/evidence/bootstrap-ca78730adefe-manifest.json"
    manifest = json.loads(evidence.read_bytes())
    for name, sha in manifest["source_hashes"].items():
        assert base.digest(BASE / name) == sha, name
    old_id = u6.docker("image", "inspect", "supero_u0_ca78730adefe_runner", "--format", "{{.Id}}").stdout.decode().strip()
    old_files = image_files(old_id, manifest["context_hashes"], "Dockerfile.u0-test")
    build = work / "candidate"
    candidate_image = u6.prepare(build)
    new_id = u6.docker("image", "inspect", candidate_image, "--format", "{{.Id}}").stdout.decode().strip()
    source = build / "context"
    manifest_new = {str(p.relative_to(source)):base.digest(p) for p in source.rglob("*") if p.is_file()}
    new_files = image_files(new_id, manifest_new, "Dockerfile")
    save(manifest_new, work / "candidate-hashes.json")
    control = base.local_service_image(base.PYTHON_IMAGE, work / "client-image.log")
    report = {"u0": OLD, "u9": NEW, "u0_runtime": old_id, "u9_runtime": new_id, "client_image": control,
              "pg12":u6.PG12, "pg19":u6.PG19, "engine":engine["Version"],
              "cpus":int(local[0]), "vm_memory_bytes":int(local[1]),"engine_id":local[2],
              "source_manifest_sha256":base.digest(evidence), "u0_source_matches":len(manifest["source_hashes"]),
              "candidate_context_sha256":base.digest(work / "candidate-hashes.json"),
              "u0_image_source_files_checked":old_files,"u9_image_source_files_checked":new_files,"runs":[]}
    save(report, work / "comparison.json")
    for n, arm in enumerate(["baseline", "candidate", "candidate", "baseline"]):
        earlier = arm == "baseline"
        cluster = u6.Cluster(u6.PG12 if earlier else u6.PG19, old_id if earlier else new_id)
        rec = {"arm":arm, "project":cluster.prefix, "network":cluster.network, "volume":cluster.volume}
        before = int(u6.docker("ps", "-q").stdout.decode().count("\n"))
        cluster.start()
        api = None
        try:
            cluster.verify()
            db = base.inspect("container", cluster.server)
            u6.docker("update", "--cpuset-cpus", "0,1", "--memory", "512m", "--memory-swap", "512m", db["Id"])
            probe = cluster.app("python", "u0_probe.py")
            rec["g0"] = json.loads(probe.stdout.decode().splitlines()[-1])
            assert rec["g0"]["passed"] and not any(rec["g0"]["counts"].values())
            uri = f"postgresql://{u6.APP}:{u6.PASSWORD}@{cluster.host}:5432/{cluster.db}"
            u6.target(cluster.token, cluster.host, cluster.db)
            api = u6.docker("create", "--name", cluster.runner, "--label", cluster.label,
                "--network", cluster.network, "--cpuset-cpus", "2", "--memory", "768m", "--memory-swap", "768m",
                "-e", "SUPERO_TEST_MODE=1", "-e", "SUPERO_TEST_RUN_ID="+cluster.token, "-e", "DATABASE_URL="+uri,
                cluster.runner_image, "python", "-m", "uvicorn", "app.main:app", "--host", "127.0.0.1",
                "--port", "8888", "--workers", "1", "--no-access-log").stdout.decode().strip()
            def verify_api():
                c = base.inspect("container", cluster.runner)
                u6.ownership(c, cluster.token)
                assert c["Id"]==api and c["Image"]==cluster.runner_image
                assert not c["Mounts"] and not c["HostConfig"]["PortBindings"]
                assert set(c["NetworkSettings"]["Networks"])=={cluster.network}
            verify_api()
            u6.docker("start", api)
            verify_api()
            cluster.verify()
            ready = "import urllib.request as u; assert u.urlopen('http://127.0.0.1:8888/api/v1',timeout=2).status==200"
            for _ in range(50):
                if u6.docker("exec", api, "python", "-c", ready, check=False).returncode == 0:
                    break
                time.sleep(.3)
            else:
                raise RuntimeError("Readiness failed on the guarded API")
            # Unique empty test DB with the same generated records, IDs and fixed clocks on both arms.
            seed = """INSERT INTO workout(id,user_email,routinedatas,date)
                SELECT i,'u9-'||i||'@example.invalid','[{"sets":[2,1],"exercise":"synthetic"}]'::json,
                       TIMESTAMP '2026-01-02 03:04:05' FROM generate_series(1,2) i;"""
            cluster.sql(seed)
            query = "SELECT id,user_email,routinedatas::jsonb,date FROM workout ORDER BY id"
            rows = cluster.sql(query)
            rec["before_rows_sha256"] = hashlib.sha256(rows.encode()).hexdigest()
            # The common client joins only the verified API's loopback namespace.
            raw = u6.docker("run", "--rm", "-i", "--network", "container:"+api, "--label", cluster.label,
                "--cpuset-cpus", "3", "--memory", "256m", "--memory-swap", "256m", "--pull", "never",
                "--entrypoint", "python", control, "-", data=(HERE/"client.py").read_bytes())
            observations = json.loads(raw.stdout)
            runfile = f"{n+1}-{arm}.json"
            save(observations, work / runfile)
            rec.update({k:v for k,v in observations.items() if k != "rows"})
            rec.update(raw=runfile, raw_sha256=base.digest(work/runfile))
            after_rows = cluster.sql(query)
            assert rows == after_rows and len(rows.splitlines()) == 2
            rec["unchanged_rows"] = True
        finally:
            if api is not None:
                verify_api()
                u6.docker("rm", "-f", api)
            cluster.clear()
        rec["cleanup_verified"] = True
        rec["other_running_before"] = before
        rec["other_running_after"] = len(u6.docker("ps", "-q").stdout.decode().splitlines())
        report["runs"].append(rec)
        save(report, work / "comparison.json")
        print(arm, rec["measured_count"], rec["measured_errors"], rec["p95_ms"], flush=True)
    assert len({r["before_rows_sha256"] for r in report["runs"]}) == 1
    for arm in ("baseline", "candidate"):
        rows = [row for r in report["runs"] if r["arm"] == arm
                for row in json.loads((work/r["raw"]).read_bytes())["rows"] if row[1] >= 50]
        report[arm] = {"requests": len(rows), "errors": sum(not r[5] for r in rows),
                       "p95_ms": sorted(r[-1] for r in rows)[math.ceil(.95 * len(rows)) - 1]}
    a,b=report["baseline"], report["candidate"]
    report["p95_regression_percent"] = (b["p95_ms"]/a["p95_ms"] - 1)*100
    report["error_rate_delta_pp"] = (b["errors"]/b["requests"] - a["errors"]/a["requests"])*100
    report["synthetic_threshold"] = ("FAIL" if report["p95_regression_percent"]>10 or
                                     report["error_rate_delta_pp"]>.1 else "PASS")
    report["representative_staging"] = "BLOCKED"
    save(report, work / "comparison.json")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
