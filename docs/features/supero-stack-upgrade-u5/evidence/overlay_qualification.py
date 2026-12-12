"""Project both Compose worker restart policies onto one fresh G0 runner's private network."""
import argparse
from datetime import datetime
import json
from pathlib import Path
import secrets
import time

from run_product import baseline as b, HERE


def wait(check, message, seconds):
    end = time.monotonic() + seconds
    while time.monotonic() < end:
        value = check()
        if value:
            return value
        time.sleep(.25)
    raise RuntimeError("Timed out waiting for " + message)


def main(token):
    b.endpoint()
    project, containers, _, _ = b.identities(token)
    _, redis, runner = containers
    b.resource_check(token, True)
    assert all(v == 0 for v in json.loads((b.LOCAL/token/"results.json").read_text()).values())
    assert json.loads((b.LOCAL/token/"manifest.json").read_text())["env"]["U0_REDIS_IMAGE"] == "redis:8.12.2@sha256:e490f9a6ba3361161b216cfd6f2fc4126c6e41d63b4c3611fb36dd3f14757030"
    def docker(*args, check=True):
        return b.command(b.DOCKER + list(args), check=check).stdout.strip()
    for name in ("broker_trace.py","product_matrix.py","product_fixture.py","overlay_driver.py"):
        docker("cp",str(HERE/name),runner+":/app/"+name)
    docker("exec","-d",runner,"python","overlay_driver.py","serve")
    def driver(*args):
        return json.loads(docker("exec",runner,"python","overlay_driver.py",*args).splitlines()[-1])
    def journal(container,path):
        value = docker("exec",container,"sh","-c",'test ! -e "$1" || cat "$1"',"probe",path,check=False)
        return [json.loads(s) for s in value.splitlines() if s.startswith("{")]
    def pending():
        return [int(docker("exec",redis,"redis-cli","--raw",op,key)) for op,key in
                (("LLEN","main-queue"),("HLEN","unacked"),("ZCARD","unacked_index"))]
    def redis_up():
        return docker("exec",redis,"redis-cli","PING",check=False) == "PONG"
    def set_aof():
        assert docker("exec",redis,"redis-cli","CONFIG","SET","appendfsync","always")=="OK"
        assert docker("exec",redis,"redis-cli","CONFIG","SET","appendonly","yes")=="OK"
        wait(lambda: "aof_rewrite_in_progress:0" in docker("exec",redis,"redis-cli","info","persistence"),
             "AOF rewrite",10)
    set_aof()
    results = {}
    for overlay in ("dev","prod"):
        raw = docker("compose","--env-file","/dev/null","-f","docker-compose.yml",
                                   "-f","docker-compose."+overlay+".yml","config","--format","json",
                                   "worker","redis")
        config = json.loads(raw[raw.index("{"):])
        policies = config["services"]["worker"]
        restart = policies.get("restart","no")
        assert restart == ("always" if overlay=="prod" else "no")
        assert policies["command"] == ["python","-m","app.worker"]
        for fault in ("dead","stall"):
            prefix = overlay+fault+("amb" if fault=="dead" else "pre")
            owned = "supero.u5.overlay="+secrets.token_hex(12)
            name = project+"_"+prefix
            assert b.inspect("container",name) is None
            cid = docker("create","--name",name,"--label",owned,"--network","container:"+runner,
                         "--restart",restart,"-e","SUPERO_TEST_MODE=1","-e","SUPERO_TEST_RUN_ID="+token,
                         "-e",f"DATABASE_URL=postgresql://supero_test:synthetic_only@supero-test-db-{token}:5432/supero_upgrade_test_{token}",
                         "-e","U5_RECEIVER_PORT=21874","-e","U5_OVERLAY_FIXTURE=1","-e","PYTHONPATH=/app",
                         project+"_runner",*policies["command"])
            def state():
                obj = b.inspect("container",name)
                assert obj and obj["Id"]==cid and obj["Config"]["Labels"].get("supero.u5.overlay")==owned.split("=")[1]
                return obj
            def processes():
                # Docker top reports VM-host PIDs and start times for this container.
                lines = docker("top", cid, "-eo", "pid,lstart").splitlines()
                return [line.strip() for line in lines[1:] if line.strip()]
            def output():
                return docker("logs",cid)
            def effects():
                return [r for r in journal(runner,"/tmp/u5-overlay-effects") if r["token"]==prefix+"follower"]
            try:
                state()
                for file,dest in (("broker_trace.py","broker_trace.py"),("product_fixture.py","product_fixture.py"),
                                  ("overlay_hook.py","sitecustomize.py")):
                    docker("cp",str(HERE/file),cid+":/app/"+dest)
                docker("start",cid)
                wait(lambda:"Consumer ready, boot=" in output(),"boot-specific probe",30)
                first_start = state()["State"]["StartedAt"]
                old_processes = processes()
                assert len(old_processes) >= 4
                first_namespace = docker("exec",cid,"readlink","/proc/1/ns/pid")
                if fault=="stall":
                    docker("exec",cid,"touch","/tmp/u5-arm-before-dispatch")
                [intent] = driver("produce",prefix)
                if fault=="dead":
                    wait(effects,"accepted first POST",15)
                else:
                    wait(lambda:"yes"==docker("exec",cid,"sh","-c","test ! -f /tmp/u5-before-dispatch || echo yes"),
                         "prefork pre-effect barrier",15)
                before = journal(cid,"/tmp/broker-trace.jsonl")
                original = [r["id"] for r in before if r["event"]=="attempt"][-1]
                ids = docker("exec",redis,"redis-cli","--raw","HVALS","unacked")
                assert original in ids and pending()[1:] == [1,1]
                child = docker("exec",cid,"sh","-ec",
                               """for p in $(cat /proc/1/task/1/children); do if tr '\\0' ' ' </proc/$p/cmdline | grep -q 'celery'; then echo $p; break; fi; done""")
                assert child.isdigit() and int(child)>1
                # Freeze the reserved parent before broker loss; leave the parent stopped
                # for the nonconsumer case or terminate it for the independent exit case.
                docker("exec",cid,"kill","-STOP",child)
                docker("stop",redis)
                docker("start",redis)
                wait(redis_up,"Redis restart",15)
                if fault=="dead":
                    docker("exec",cid,"kill","-KILL",child)
                else:
                    assert not effects(), "pre-effect injection already produced an effect"
                if overlay=="dev":
                    wait(lambda: not state()["State"]["Running"],"fenced stopped worker",105)
                    assert state()["RestartCount"] == 0
                    docker("start",cid)
                else:
                    wait(lambda: state()["RestartCount"]>=1,"Docker replacement",105)
                start=time.monotonic()
                wait(lambda: len(set(s.split("boot=")[1].split()[0] for s in output().splitlines()
                                     if "Consumer ready, boot=" in s))>=2,"replacement probe",30)
                ready=time.monotonic()
                def finished():
                    rows=journal(cid,"/tmp/broker-trace.jsonl")
                    return rows if any(r["id"]==original and r["event"]=="ack" for r in rows) and effects() else None
                rows=wait(finished,"original ID ACK and effect",150)
                row=driver("status")[intent]
                if row["state"]!="accepted":
                    wait(lambda:driver("status")[intent]["state"]=="accepted","terminal intent",max(1,150-(time.monotonic()-ready)))
                    row=driver("status")[intent]
                assert len(effects())==(2 if fault=="dead" else 1)
                wait(lambda:pending()==[0,0,0],"empty QoS",15)
                replaced_at = state()["State"]["StartedAt"]
                replacement_namespace = docker("exec",cid,"readlink","/proc/1/ns/pid")
                new_processes = processes()
                assert len(new_processes) >= 4 and not set(old_processes).intersection(new_processes)
                assert replaced_at != first_start
                if fault == "stall":
                    assert effects()[0]["utc"] >= datetime.fromisoformat(replaced_at).timestamp()
                results[prefix]=dict(old_processes=old_processes,new_processes=new_processes,old_namespace=first_namespace,
                                     new_namespace=replacement_namespace,row=row, original=original, receipt=effects(), events=[r for r in rows if r["id"]==original],
                                     first_start=first_start,replacement_start=state()["State"]["StartedAt"],
                                     restart=state()["RestartCount"],policy=restart,ready_seconds=ready-start,
                                     terminal_seconds=time.monotonic()-ready,pending=pending())
                (b.LOCAL/token/"u5-overlay-completed.json").write_text(json.dumps(results,indent=2))
            finally:
                state()
                docker("rm","-f",cid)
                b.resource_check(token,True)
            set_aof()
    print(json.dumps(results,indent=2))


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("token")
    main(parser.parse_args().token)
