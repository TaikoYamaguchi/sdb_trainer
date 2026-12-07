"""Exercise both historical workout repositories and the repair against the isolated repaired U0 API."""
import argparse
from contextlib import ExitStack
import hashlib
import importlib.util
import json
from pathlib import Path
import re
import subprocess
import sys
import time
from unittest.mock import patch

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[5]
PJ = REPO.parent
BASE = PJ/"sdb_trainer-issue-5"
EVIDENCE = REPO/"docs/features/supero-stack-upgrade-u0/evidence"
sys.path.insert(0, str(REPO/"scripts"))
import u0_baseline as base
import u6_rehearsal as pg
from u8_fixture import Fixture, ENV, negative
from u9_stack import engine

spec = importlib.util.spec_from_file_location("u9_perf", HERE.parents[1]/"performance/rehearse.py")
performance = importlib.util.module_from_spec(spec)
spec.loader.exec_module(performance)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def save(path, obj):
    path.write_text(json.dumps(obj,indent=2)+"\n")


def checked_context():
    manifest = json.loads((EVIDENCE/"bootstrap-ca78730adefe-manifest.json").read_bytes())
    context = BASE/".u0-runtime/ca78730adefe/context"
    expected = manifest["context_hashes"]
    assert {str(p.relative_to(context)) for p in context.rglob("*") if p.is_file()} == set(expected)
    for path, checksum in expected.items():
        src = context/path
        assert src == src.resolve() and base.digest(src) == checksum
    return manifest, context


def run(args):
    clients = args.clients
    output = args.output
    for p in (clients, output):
        assert p == p.resolve() and p.is_relative_to(PJ/"scratch")
    assert not output.exists()
    builds = json.loads((clients/"builds.json").read_bytes())
    assert set(builds["clients"]) == {"cbc", "gcm", "repair"}
    old_negative = json.loads(subprocess.check_output([sys.executable,"-B","scripts/u0_negative.py"], cwd=BASE, env=ENV))
    pg.negatives()
    assert old_negative["passed"] and negative() == 12
    vm = Fixture(args.workspace)
    engine(vm)
    manifest, context = checked_context()
    old = performance.OLD
    historic = json.loads((HERE.parents[1]/"performance/requalification/b40234a6/comparison.json").read_bytes())
    assert historic["u0"] == old
    rec = {"status": "incomplete", "server_source": old, "bootstrap_manifest_revision": manifest["source_revision"],
           "historical_image": historic["u0_runtime"], "context_sha256": digest(json.dumps(manifest["context_hashes"],sort_keys=True).encode()),
           "manifest_sha256": base.digest(EVIDENCE/"bootstrap-ca78730adefe-manifest.json"),
           "old_negative_count": old_negative["cases"], "u6_negative_count": 64, "u8_negative_count":12,
           "client_builds":builds, "cohorts":{}}
    with ExitStack() as patches:
        patches.enter_context(patch.object(base, "DOCKER", vm.cli))
        patches.enter_context(patch.object(base, "endpoint", lambda: engine(vm)))
        patches.enter_context(patch.object(base, "ENV", ENV))
        iidfile = vm.directory/"image"
        with (vm.directory/"build.log").open("wb") as log:
            subprocess.run([*vm.cli,"build","--platform","linux/arm64","-f",context/"Dockerfile.u0-test",
                            "--iidfile",iidfile,context],stdout=log,stderr=subprocess.STDOUT,check=True,env=ENV)
        image = pg.docker("image","inspect",iidfile.read_text().strip(),"--format","{{.Id}}").stdout.decode().strip()
        assert re.fullmatch(r"sha256:[0-9a-f]{64}",image)
        rec["rebuilt_image"] = image
        rec["packaged_files"] = performance.image_files(image,manifest["context_hashes"],"Dockerfile.u0-test")
        installed = pg.docker("run","--rm","--network","none","--pull","never",image,"python","-m","pip","freeze").stdout
        assert installed == (EVIDENCE/"run-61d8b4ac01a4-pip-freeze.txt").read_bytes()
        rec["pip_freeze_sha256"] = digest(installed)
        rec["distributions"] = len(installed.splitlines())
        base.local_service_image(pg.PG12,vm.directory/"pg-image.log")
        cluster = pg.Cluster(pg.PG12,image)
        rec.update(project=cluster.prefix,database=cluster.db,host=cluster.host,network=cluster.network,
                   volume=cluster.volume,pg12=pg.PG12)
        api = None
        sql_cutoffs = []
        rec["db_cutoffs"] = sql_cutoffs
        cluster.start()
        try:
            cluster.verify()
            rec["g0_positive"] = json.loads(cluster.app("python","u0_probe.py").stdout.splitlines()[-1])
            positive = rec["g0_positive"]
            assert positive["passed"] and positive["all_ddl_targets_verified"] and not any(positive["counts"].values())
            pg.target(cluster.token,cluster.host,cluster.db)
            url = f"postgresql://{pg.APP}:{pg.PASSWORD}@{cluster.host}:5432/{cluster.db}"
            api = pg.docker("create","--name",cluster.runner,"--label",cluster.label,"--network",cluster.network,
                "-e","SUPERO_TEST_MODE=1","-e","SUPERO_TEST_RUN_ID="+cluster.token,"-e","DATABASE_URL="+url,
                image,"python","-m","uvicorn","app.main:app","--host","127.0.0.1","--port","8888",
                "--workers","1","--no-access-log").stdout.decode().strip()

            def verify_api():
                cluster.verify()
                obj = base.inspect("container",cluster.runner)
                pg.ownership(obj,cluster.token)
                assert obj["Id"] == api and obj["Image"] == image
                assert not obj["Mounts"] and not obj["HostConfig"]["PortBindings"]
                assert set(obj["NetworkSettings"]["Networks"]) == {cluster.network}

            verify_api()
            pg.docker("start",api)
            verify_api()
            for _ in range(50):
                if pg.docker("exec",api,"python","-c","import urllib.request as u; assert u.urlopen('http://127.0.0.1:8888/api/v1', timeout=2).status==200",check=False).returncode == 0:
                    break
                time.sleep(.3)
            else:
                raise RuntimeError("Predecessor failed its loopback readiness probe")
            for name, row in builds["clients"].items():
                program = (clients/name/"workout").read_bytes()
                assert digest(program) == row["executable_sha256"]
                # No filesystem mounts or transport bridges. Only the verified client binary enters this container.
                pg.docker("exec","-i",api,"python","-c",
                    "import sys,hashlib,pathlib; b=sys.stdin.buffer.read(); assert hashlib.sha256(b).hexdigest()==sys.argv[2]; "
                    "p=pathlib.Path(sys.argv[1]); assert not p.exists(); p.write_bytes(b); p.chmod(0o500)",
                    "/tmp/u9-"+name,row["executable_sha256"],data=program)

            expected = {}
            def cutoff(stage):
                rows = [json.loads(s) for s in cluster.sql("SELECT row_to_json(w) FROM workout w ORDER BY id;").splitlines()]
                assert len(rows) == len(expected)
                for row in rows:
                    ident, marker, weight = expected[row["user_email"]]
                    assert row["id"] == ident
                    routines = row["routinedatas"]
                    if isinstance(routines,str):
                        routines = json.loads(routines)
                    assert routines == [{"name":marker,"mode":0,"routine_time":135,"exercises":[
                        {"name":"fixture","rest":30,"isCardio":False,"sets":[
                            {"index":0,"weight":weight,"reps":8,"ischecked":True}]}]}]
                sql_cutoffs.append({"stage":stage,"rows":rows})

            cutoff("before")
            for name in ("cbc","gcm"):
                account = f"u9-{name}-{cluster.token}@example.invalid"
                receipt = []
                rec["cohorts"][name] = receipt
                def client(label, command, marker, weight, ident):
                    verify_api()
                    raw = pg.docker("exec","-e","FIXTURE_ACCOUNT="+account,api,"/tmp/u9-"+label,
                                    command,marker,str(weight),str(ident)).stdout
                    response = json.loads(raw)
                    assert response["id"] > 0 and response["account"] == account
                    assert response["operation"] == command and response["name"] == marker and response["weight"] == weight
                    receipt.append({"client":label, **response})
                    return response["id"]
                original, repaired = "original-"+account, "repaired-"+account
                ident = client(name,"create",original,52,0)
                expected[account] = (ident,original,52)
                cutoff(name+"-created")
                client("repair","read",original,52,ident)
                client("repair","edit",repaired,57,ident)
                expected[account] = (ident,repaired,57)
                cutoff(name+"-edited")
                client(name,"read",repaired,57,ident)
                client("repair","read",repaired,57,ident)
                cutoff(name+"-reopened")
            assert len(sql_cutoffs) == 7 and all(len(rec["cohorts"][key]) == 5 for key in ("cbc", "gcm"))
        finally:
            if api is not None:
                verify_api()
                pg.docker("rm","-f",api)
            cluster.clear()
            rec["cleanup_verified"] = True
            save(output,rec)
        rec["status"] = "passed"
        save(output,rec)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("workspace",type=Path)
    parser.add_argument("clients",type=Path)
    parser.add_argument("output",type=Path)
    if not __debug__:
        raise SystemExit("Assertions required")
    run(parser.parse_args())
