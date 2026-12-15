from pathlib import Path
import hashlib,json,math,os,sys,time,subprocess
root=Path(sys.argv[1]).resolve()
lab=Path(__file__).resolve().parent;work=lab/'solo-load';source=lab.parent/'u9-server-cutoff-b81e03a4'
assert root==lab.parents[1]/'sdb-u9-server-test-b81e03a4' and not work.exists()
work.mkdir(mode=0o700);os.chdir(root)
sys.path.insert(0,str(root/'scripts'));import u6_rehearsal as u6
base=u6.baseline
def save(obj,path):path.write_text(json.dumps(obj,indent=2)+'\n')
HERE=Path('/Users/chanwook.lee/PJ/sdb_trainer-issue-14/docs/features/supero-stack-upgrade-u9/evidence/performance')
def main():
    u6.negatives();subprocess.run([sys.executable,'-B','scripts/u8_rehearsal.py','negative'],check=True)
    from u8_fixture import runtime
    vm=lab.parents[1]/'.u8-41ebbedff1'
    engine_uri=runtime(vm,vm/'c/u8/docker.sock')
    base.DOCKER=['docker','--config',str(vm/'cli'),'--host',engine_uri]
    def endpoint():
        assert runtime(vm,vm/'c/u8/docker.sock')==engine_uri and (vm/'c/u8/docker.sock').is_socket()
        assert u6.docker('info','--format','{{.Name}} {{.OSType}} {{.Architecture}}').stdout.strip()==b'colima-u8 linux aarch64'
        return json.loads(u6.docker('version','--format','{{json .Server}}').stdout)
    base.endpoint=endpoint
    engine=base.endpoint()
    old_receipt=json.loads((lab.parent/'u9-mobile-cutoff-b81e03a4/wire-run/pg19.json').read_bytes())
    new_receipt=json.loads((source/'transition-r3/pg19.json').read_bytes())
    bindings=json.loads((lab/'solo-bindings.json').read_bytes())
    old_id=bindings['before']['image'];new_id=bindings['after']['image']
    assert old_id!=new_id and old_receipt['image']==bindings['before']['index']
    assert all(json.loads(u6.docker('image','inspect',o['image'],'--format','{{json .RootFS.Layers}}').stdout)==o['layers'] for o in bindings.values())
    base.local_service_image(u6.PG19,work/'pg19.log')
    local=u6.docker('info','--format','{{.NCPU}} {{.MemTotal}} {{.ID}}').stdout.decode().split()
    assert engine['Arch']=='arm64' and int(local[0])>=4
    control=base.local_service_image(base.PYTHON_IMAGE,work/'client-image.log')
    report={'previous':old_receipt['revision'],'current':new_receipt['revision'],'old_image':old_id,'new_image':new_id,'postgres':u6.PG19,'client_image':control,'bindings':bindings,'driver_sha256':base.digest(Path(__file__)),'client_sha256':base.digest(HERE/'client.py'),'runs':[]}
    def ambient():
        assert not u6.docker('ps','-aq','--filter','name=supero_').stdout.strip()
        return sorted(u6.docker('ps','-q','--no-trunc').stdout.decode().splitlines())
    others=ambient();assert not others
    report['ambient_ids_sha256']=hashlib.sha256(json.dumps(others).encode()).hexdigest()
    for n, arm in enumerate(["baseline", "candidate", "candidate", "baseline"]):
        earlier = arm == "baseline"
        cluster = u6.Cluster(u6.PG19, old_id if earlier else new_id)
        rec = {"arm":arm, "project":cluster.prefix, "network":cluster.network, "volume":cluster.volume}
        before = int(u6.docker("ps", "-q").stdout.decode().count("\n"))
        assert ambient()==others and before==len(others)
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
        assert ambient()==others and rec["other_running_after"]==before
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

main()
