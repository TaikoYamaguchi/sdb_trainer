"""Rehearse fenced Redis 7 RDB -> candidate AOF and restore in fresh owned volumes."""
import hashlib
import json
from pathlib import Path
import secrets
import shutil
import subprocess
import tempfile
import time

from broker_qualification import OLD_REDIS, OLD_WORKER
from probe import docker, REDIS, ROOT, HERE
from run_product import baseline as b


def main(candidate_image):
    b.endpoint()
    negative = json.loads(subprocess.check_output(["python3",str(ROOT/"scripts/u0_negative.py")]))
    assert negative["passed"] and all(not any(r["counters"].values()) for r in negative["results"])
    runtime = b.command(b.DOCKER + ["compose","--env-file","/dev/null","-f","docker-compose.yml",
                                    "config","--format","json","redis"]).stdout
    product = json.loads(runtime[runtime.index("{"):])["services"]["redis"]
    assert product["image"] == REDIS
    # Compose's JSON config escapes dollars intended for the container.
    command=[part.replace("$$","$") for part in product["command"]]
    owner="u5-backout-"+secrets.token_hex(10)
    label="supero.u5.backout="+owner
    resources=[]
    def create(kind,*args):
        cid=docker(kind,"create","--label",label,*args)
        resources.append((kind,cid))
        return cid
    def own(kind,cid):
        info=json.loads(docker(kind,"inspect",cid))[0]
        labels=info["Config"]["Labels"] if kind=="container" else info["Labels"]
        assert labels.get("supero.u5.backout")==owner
    def start_redis(volume,image,cmd,snapshot=None,expect_fail=False,persistence=None):
        cid=create("container","--network",network,"--network-alias","redis","--mount",
                   "type=volume,source="+volume+",target=/data",image,*cmd)
        if persistence:
            docker("cp",str(persistence)+"/.",cid+":/data/")
        if snapshot:
            docker("cp",str(snapshot),cid+":/data/dump.rdb")
        docker("start",cid)
        end=time.monotonic()+15
        while time.monotonic()<end:
            if docker("inspect","--format","{{.State.Running}}",cid)=="false":
                assert expect_fail and docker("inspect","--format","{{.State.ExitCode}}",cid)!="0"
                return cid
            try:
                if docker("exec",cid,"redis-cli","PING")=="PONG":
                    assert not expect_fail
                    return cid
            except subprocess.CalledProcessError:
                pass
            time.sleep(.1)
        raise AssertionError("Redis readiness")
    def stop(cid):
        own("container",cid)
        docker("stop",cid)
    def runner(image,old=False):
        cid=create("container","--network",network,"-w","/tmp",image,"sleep","infinity")
        docker("start",cid)
        for name in ("broker_trace.py","broker_cases.py"):
            docker("cp",str(HERE/name),cid+":/tmp/"+name)
        if old:
            for name in ("app/__init__.py","app/core/__init__.py","app/tasks.py","app/core/celery_app.py"):
                data=subprocess.check_output(["git","show","5052a8a1:backend/"+name],cwd=ROOT,text=True)
                docker("exec","-i",cid,"python","-c",
                       "import sys,pathlib;p=pathlib.Path(sys.argv[1]);p.parent.mkdir(parents=True,exist_ok=True);p.write_text(sys.stdin.read())",
                       name,stdin=data)
        else:
            # Verify the worker task sources being exercised by the sender image.
            for name in ("app/tasks.py","app/core/celery_app.py"):
                expected=hashlib.sha256((ROOT/"backend"/name).read_bytes()).hexdigest()
                assert docker("exec",cid,"sha256sum","/app/"+name).split()[0]==expected
        return cid
    def py(cid,code,*args):
        return json.loads(docker("exec","-e","PYTHONPATH=/tmp:/app",cid,"python","-c",
                                 "from broker_cases import *\n"+code,*args).splitlines()[-1])
    def volume(suffix):
        name=owner+"-"+suffix
        assert b.inspect("volume",name) is None
        return create("volume",name)
    record=dict(owner=owner,old_worker=OLD_WORKER,old_server=OLD_REDIS,server=REDIS,
                worker=docker("image","inspect",candidate_image,"--format","{{.Id}}"))
    try:
        network=create("network","--internal",owner)
        assert docker("network","inspect",network,"--format","{{.Internal}}")=="true"
        old=runner(OLD_WORKER,True)
        new=runner(candidate_image)
        pre=start_redis(volume("before"),OLD_REDIS,["redis-server","--appendonly","no"])
        job=py(old,'jid=submit(EXAMPLE,"original"); assert pending()["ready"]==[jid] and broker.save(); print(json.dumps(jid))')
        record["original_id"]=job
        stop(pre)
        with tempfile.TemporaryDirectory(dir=ROOT/".u0-runtime") as folder:
            backup=Path(folder)/"legacy.rdb"
            docker("cp",pre+":/data/dump.rdb",str(backup))
            record["pre_backup_sha256"]=hashlib.sha256(backup.read_bytes()).hexdigest()
            clone=volume("clone")
            fail=start_redis(clone,REDIS,command,backup,expect_fail=True)
            record["unconverted_exit"]=docker("inspect","--format","{{.State.ExitCode}}",fail)
            converting=start_redis(clone,REDIS,["redis-server","--appendonly","no","--appendfsync","always"])
            before=py(new,'assert pending()["ready"]==[sys.argv[1]];print(json.dumps(broker.lindex(QUEUE,0)))',job)
            assert docker("exec",converting,"redis-cli","CONFIG","SET","appendonly","yes")=="OK"
            end=time.monotonic()+30
            while time.monotonic()<end:
                data=docker("exec",converting,"redis-cli","INFO","persistence").splitlines()
                if all(k in data for k in ("aof_enabled:1","aof_rewrite_in_progress:0","aof_last_bgrewrite_status:ok")):
                    break
                time.sleep(.1)
            else:
                raise AssertionError("AOF rewrite failed")
            stop(converting)
            active=start_redis(clone,REDIS,command)
            after=py(new,'print(json.dumps(broker.lindex(QUEUE,0)))')
            assert before==after
            record["preserved_sha256"]=hashlib.sha256(after.encode()).hexdigest()
            run='w=start(False); rows=success(sys.argv[1],"test task returns original");stop(w);assert pending()==EMPTY;print(json.dumps(rows))'
            record["candidate_legacy"]=py(new,run,job)
            sentinel=py(new,'jid=submit(EXAMPLE,"incremental queue"); assert pending()["ready"]==[jid]; print(json.dumps(jid))')
            stop(active)
            intact=Path(folder)/"intact"
            intact.mkdir()
            docker("cp",active+":/data/appendonlydir",str(intact))
            torn=Path(folder)/"torn"
            shutil.copytree(intact,torn)
            active_dir=torn/"appendonlydir"
            listed=(active_dir/"appendonly.aof.manifest").read_text().splitlines()
            segment=active_dir/next(row.split()[1] for row in reversed(listed) if "type i" in row)
            raw=segment.read_bytes()
            offset=raw.rfind(sentinel.encode())
            assert offset != -1 and len(raw) > offset+36
            segment.write_bytes(raw[:offset+18])
            torn_hash=hashlib.sha256(segment.read_bytes()).hexdigest()
            previous_command=[part.replace(" --aof-load-truncated no","") for part in command]
            assert previous_command != command
            relaxed=start_redis(volume("torn-previous"),REDIS,previous_command,persistence=torn)
            observed=py(new,'print(json.dumps(pending()["ready"]))')
            assert sentinel not in observed
            stop(relaxed)
            repaired=Path(folder)/"previous-repair.aof"
            docker("cp",relaxed+":/data/appendonlydir/"+segment.name,str(repaired))
            assert repaired.stat().st_size < segment.stat().st_size
            strict=start_redis(volume("torn-strict"),REDIS,command,
                               persistence=torn,expect_fail=True)
            retained=Path(folder)/"torn-fenced.aof"
            docker("cp",strict+":/data/appendonlydir/"+segment.name,str(retained))
            assert hashlib.sha256(retained.read_bytes()).hexdigest()==torn_hash
            record["truncated_tail"]=dict(id=sentinel,previous_ready=observed,source_bytes=len(raw),
                                          copied_bytes=segment.stat().st_size,corrupt_sha256=torn_hash,
                                          previous_repaired_bytes=repaired.stat().st_size,
                                          retained_sha256=hashlib.sha256(retained.read_bytes()).hexdigest(),
                                          file=segment.name,strict_exit=docker("inspect","--format","{{.State.ExitCode}}",strict))
            damaged=Path(folder)/"partial"
            shutil.copytree(intact,damaged)
            manifest=damaged/"appendonlydir/appendonly.aof.manifest"
            records=manifest.read_text().splitlines()
            incremental=[line.split()[1] for line in records if "type i" in line]
            assert incremental
            manifest.write_text("\n".join(line for line in records if "type i" not in line)+"\n")
            segments={name:hashlib.sha256((damaged/"appendonlydir"/name).read_bytes()).hexdigest()
                      for name in incremental}
            assert any(sentinel.encode() in (damaged/"appendonlydir"/name).read_bytes() for name in incremental)
            # Preserve the old admission outcome for the exact same synthetic damaged directory.
            previous=Path(folder)/"reviewed-compose.yml"
            previous.write_bytes(subprocess.check_output(["git","show","d0e9387e:docker-compose.yml"],cwd=ROOT))
            raw=b.command(b.DOCKER+["compose","--env-file","/dev/null","-f",str(previous),"config",
                                    "--format","json","redis"]).stdout
            old_cmd=[part.replace("$$","$") for part in json.loads(raw[raw.index("{"):])["services"]["redis"]["command"]]
            prior=start_redis(volume("previous-admission"),REDIS,old_cmd,persistence=damaged)
            prior_ids=py(new,'print(json.dumps(pending()["ready"]))')
            assert sentinel not in prior_ids
            stop(prior)
            fenced=start_redis(volume("partial"),REDIS,command,persistence=damaged,expect_fail=True)
            preserved=Path(folder)/"fenced"
            preserved.mkdir()
            docker("cp",fenced+":/data/appendonlydir",str(preserved))
            assert all(hashlib.sha256((preserved/"appendonlydir"/n).read_bytes()).hexdigest()==h
                       for n,h in segments.items())
            badlink=Path(folder)/"dangling"
            shutil.copytree(intact,badlink)
            (badlink/"appendonlydir/orphan-link").symlink_to("missing")
            rejected_link=start_redis(volume("dangling"),REDIS,command,persistence=badlink,expect_fail=True)
            good=start_redis(volume("intact"),REDIS,command,persistence=intact)
            assert py(new,'print(json.dumps(pending()["ready"]))')==[sentinel]
            sentinel_run=run.replace("returns original","returns incremental queue")
            record["partial_manifest"]=dict(id=sentinel,previous_ready=prior_ids,prior_revision="d0e9387e",
                rejected_exit=docker("inspect","--format","{{.State.ExitCode}}",fenced),
                dangling_exit=docker("inspect","--format","{{.State.ExitCode}}",rejected_link),
                retained_segments=segments,intact_manifest=records,
                intact_control=py(new,sentinel_run,sentinel))
            stop(good)
            restored=start_redis(volume("old-restore"),OLD_REDIS,["redis-server","--appendonly","no"],backup)
            record["restored_legacy"]=py(old,run,job)
            record["old_registry"]={}
            for task,args in (("app.tasks.deliver_notification",[1,100]),("app.tasks.worker_probe",["synthetic","nonce"])):
                incompatible=py(new,'print(json.dumps(celery_app.send_task(sys.argv[1],args=json.loads(sys.argv[2])).id))',task,json.dumps(args))
                record["old_registry"][task]=py(old,'print(json.dumps(legacy_negative(sys.argv[1])))',incompatible)
            stop(restored)
    finally:
        for kind,cid in reversed(resources):
            own(kind,cid)
            docker(kind,"rm",*(["-f"] if kind=="container" else []),cid)
        for kind in ("container","volume","network"):
            assert not docker(kind,"ls",*(["-a"] if kind=="container" else []),"-q","--filter","label="+label)
    record["owned_cleanup_verified"]=True
    print(json.dumps(record,indent=2))


if __name__=="__main__":
    import sys
    main(sys.argv[1])
