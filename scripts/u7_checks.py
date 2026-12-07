"""Run observable U7 API, admin and recovery checks on an admitted Fixture."""
import concurrent.futures
import json
import secrets
import re
import time

from u7_stack import base, docker, FEATURE, LABEL, NGINX, PGADMIN, require, u6


def exercise(f):
    f.verify()
    evidence = FEATURE / "evidence"
    marker = "u7-private-" + secrets.token_hex(12)
    result = dict(overlay=f.mode,project=f.project,architecture="linux/arm64")
    ca = (f.tls/"fullchain.pem").read_text()
    probe = (evidence/"client.py").read_bytes()

    def client(action, *args, via="backend"):
        cid = f.cid(via)
        p = docker("exec","-i","-e","U7_CA="+ca,"-e","U7_OVERLAY="+f.mode,"-e","U7_MARKER="+marker,"-e","U7_PASSWORD="+f.admin_password,
                   cid,"python","-",action,*args,data=probe,check=False)
        if p.returncode:
            # The probe emits assertions about HTTP outcomes. Keep diagnostics private.
            (f.directory/"client-failure.log").write_bytes(p.stderr)
            raise RuntimeError(f"fixture client {action} failed; see {f.directory}/client-failure.log")
        return json.loads(p.stdout)

    def query(sql):
        return docker("exec","-e","PGPASSWORD="+u6.PASSWORD,f.cid("postgres"),"psql","-XwqAt","-v","ON_ERROR_STOP=1",
                      "-h",f.cluster.host,"-U",u6.APP,"-d",f.cluster.db,"-c",sql).stdout.decode().strip()

    def sessions():
        return [int(v) for v in query("SELECT count(*) FILTER (WHERE state='idle'), count(*) FILTER "
            "(WHERE state LIKE 'idle in transaction%') FROM pg_stat_activity WHERE datname=current_database() AND pid<>pg_backend_pid()").split("|")]

    def until_healthy(service):
        cid = f.cid(service)
        for _ in range(150):
            info = base.inspect("container",cid)
            if info["State"].get("Health",{}).get("Status")=="healthy":
                return
            time.sleep(.5)
        raise RuntimeError(service+" failed to become healthy")

    def address(cid):
        return base.inspect("container",cid)["NetworkSettings"]["Networks"][f.network]["IPAddress"]

    forbidden = [marker.encode(), f.admin_password.encode(), u6.PASSWORD.encode(), b"-----BEGIN PRIVATE KEY-----"]

    def check_logs(service):
        output = docker("logs", f.cid(service))
        require(all(word not in output.stdout+output.stderr for word in forbidden), service+" leaked a fixture value")

    result["root"] = client("root")
    initial_count = int(query('SELECT count(*) FROM "temporaryVideo"'))
    uploaded = client("upload")
    result["upload"] = uploaded
    def check_row():
        count = int(query('SELECT count(*) FROM "temporaryVideo"'))
        path = query('SELECT video FROM "temporaryVideo" WHERE id='+str(int(uploaded["row"])))
        require(count==initial_count+1 and path=="/app/app/videos/"+uploaded["name"],"upload row differed")
    check_row()
    image = client("upload_image")
    result["image"] = image
    admin = client("register")
    result["pgadmin"] = admin
    check_logs("pgadmin")
    f.compose("up","-d","--no-deps","--no-build","--force-recreate","--wait","pgadmin")
    require(client("reconnect")==admin,"admin account or registration changed")
    cids = {s:f.cid(s) for s in ("backend","nginx","postgres","worker")}
    nginx_started = base.inspect("container",cids["nginx"])["State"]["StartedAt"]
    before = address(cids["backend"])
    check_logs("backend")
    f.compose("rm","--stop","--force","backend")
    # Hold the first available IP while checking an upstream with observable headers/timeout.
    # Both containers share only this internal network. No database connection is made by the observer.
    observer = docker("run","-d","--pull","never","--network",f.network,"--network-alias","backend",
                      "--label",f"{LABEL}={f.token}","--entrypoint","python",f.image,
                      "-c",(evidence/"proxy_upstream.py").read_text()).stdout.decode().strip()
    try:
        time.sleep(2)
        result["proxy"] = client("headers",via="worker")
        # Retain the observer's IP until Docker has allocated the replacement.
        f.compose("up","-d","--no-deps","--no-build","--pull","never","backend")
    finally:
        require(base.inspect("container",observer)["Config"]["Labels"].get(LABEL)==f.token,"observer owner mismatch")
        docker("rm","-f",observer)
    until_healthy("backend")
    replacement = f.cid("backend")
    require(replacement!=cids["backend"] and address(replacement)!=before,"backend address did not change")
    require(f.cid("nginx")==cids["nginx"] and base.inspect("container",cids["nginx"])["State"]["StartedAt"]==nginx_started,
            "proxy restarted during replacement")
    # DNS validity is one second. Wait for the actual upstream response through the same running proxy.
    until_healthy("nginx")
    result["replacement"] = dict(old=before,new=address(replacement),nginx_started=nginx_started,
                                 retrieved=client("retrieve",json.dumps(uploaded)),
                                 image=client("read_image",json.dumps(image)))
    check_row()
    condition = base.inspect("container",f.cid("postgres"))["Config"]["Healthcheck"]["Test"]
    require(condition[0]=="CMD-SHELL","PG health check type changed")
    denied = docker("exec","-e","POSTGRES_PASSWORD="+marker,f.cid("postgres"),"sh","-c",condition[1],check=False)
    require(denied.returncode and b"password authentication failed" in denied.stderr,"incorrect PG credential admitted")
    def fresh_worker_ack(previous=None):
        for _ in range(140):
            log = docker("logs","--tail","120",f.cid("worker"))
            matches = re.findall(rb"Consumer ready, boot=([a-f0-9]+) probe=([a-f0-9]+)",log.stdout+log.stderr)
            if matches and matches[-1] != previous:
                return matches[-1]
            time.sleep(.5)
        raise RuntimeError("worker did not acknowledge a fresh current-boot probe")

    from u7_drain_checks import qualify_admission_timeout, qualify_drain, startup_controls
    result["startup_coordination"] = startup_controls(f)
    result["coordinated_restart"] = qualify_drain(f, uploaded, query)
    result["admission_timeout"] = qualify_admission_timeout(f, uploaded, query)
    states = sessions()
    result["restart"] = {}
    # Probe the actual DB-backed route throughout a dependency restart. Count every response.
    for service in ("postgres","redis","worker"):
        old_ack = fresh_worker_ack()
        client_id = f.cid("backend")
        codes = []
        cmd = ["exec",client_id,"python","-c",
               "import requests,sys; print(requests.get(sys.argv[1],timeout=5).status_code)",
               "http://nginx/api/videos/"+uploaded["name"]]
        started = time.monotonic()
        with concurrent.futures.ThreadPoolExecutor(max_workers=1) as pool:
            restart = pool.submit(f.compose,"restart",service)
            while not restart.done():
                p = docker(*cmd,check=False)
                codes.append(p.stdout.decode().strip() if p.returncode==0 else "error")
                time.sleep(.15)
            restart.result()
        until_healthy(service)
        until_healthy("worker")
        barrier_ack = fresh_worker_ack()
        after_ack = fresh_worker_ack(barrier_ack)
        if service == "worker":
            require(after_ack[0] != old_ack[0], "worker boot was not replaced")
        views_sql = 'SELECT views FROM "temporaryVideo" WHERE id='+str(int(uploaded["row"]))
        initial_views = int(query(views_sql))
        row = client("retrieve",json.dumps(uploaded))
        require(int(query(views_sql))==initial_views+1, "post-readiness write was not committed exactly once")
        check_row()
        result["restart"][service] = dict(seconds=round(time.monotonic()-started,3),during=codes,after=row,committed_views_delta=1,
                                         fresh_worker_ack=[part.decode() for part in after_ack])
    for _ in range(3):
        client("retrieve",json.dumps(uploaded))
    idle, transaction = sessions()
    require(transaction==0 and idle<=states[0]+2,"unreleased database sessions")
    result["connections"] = dict(before=states,after=[idle,transaction])
    result["busy_worker"] = busy_worker(f)
    result["fail_closed"] = startup_negatives(f, forbidden)
    for service in ("nginx","backend","worker","pgadmin","postgres","redis"):
        check_logs(service)
    for name in ("access","error"):
        output = docker("exec",f.cid("nginx"),"cat",f"/var/log/nginx/{name}.log").stdout
        require(all(word not in output for word in forbidden),"proxy log leaked a fixture value")
        if name=="access":
            require(b' 413 ' in output and b' 200 ' in output,"missing proxy evidence")
    (f.directory/"observations.json").write_text(json.dumps(result,indent=2)+"\n")
    for service, receipt in result["restart"].items():
        require(receipt["during"] and set(receipt["during"])=={"200"}, service+" interrupted a DB-backed request")
    return result


def busy_worker(f):
    """Queue five U5 control deliveries before boot; use the normal U7 health check."""
    f.verify()
    original = f.file.read_bytes()
    f.compose("stop","worker")
    producer = b"""
import json
from test_safety import require_test_target
require_test_target()
from app.tasks import celery_app
print(json.dumps([celery_app.send_task('app.tasks.example_task',args=['independent busy control']).id for _ in range(5)]))
"""
    ids = json.loads(docker("exec","-i",f.cid("backend"),"python","-",data=producer).stdout)
    require(len(set(ids))==5, "backlog producer did not submit five tasks")
    model = json.loads(original)
    model["services"]["worker"]["environment"].update(U5_INDEPENDENT_BUSY="1",PYTHONPATH="/tmp/u5-backlog:/app")
    f.file.write_text(json.dumps(model))
    try:
        f.compose("up","--no-start","--no-deps","--force-recreate","--no-build","worker")
        cid = f.cid("worker")
        hook = base.ROOT/"docs/features/supero-stack-upgrade-u5/evidence/independent/sitecustomize.py"
        # Python's site machinery loads this known U5 hook from /tmp.
        # Use the same path for all children, including the prefork consumer.
        # The container is still stopped, so create the exact PYTHONPATH directory
        # by copying a directory with the single reviewed hook.
        hookdir = f.directory/"u5-backlog"
        hookdir.mkdir()
        (hookdir/"sitecustomize.py").write_bytes(hook.read_bytes())
        docker("cp",str(hookdir),cid+":/tmp/u5-backlog")
        launched = time.monotonic()
        f.compose("start","--wait","--wait-timeout","90","worker")
        ready_after = time.monotonic()-launched
        require(ready_after < 60, "busy worker missed Compose readiness deadline")
        for _ in range(200):
            p = docker("exec",cid,"cat","/tmp/u5-backlog-trace",check=False)
            rows = [json.loads(line) for line in p.stdout.splitlines()] if not p.returncode else []
            matches = [r for r in rows if r["id"] in ids]
            ack = docker("logs","--tail","120",cid)
            probes = re.findall(rb"Consumer ready, boot=([a-f0-9]+) probe=([a-f0-9]+)",ack.stdout+ack.stderr)
            if len(matches)==5 and probes:
                break
            time.sleep(.5)
        require([r["id"] for r in matches]==ids and len({r["boot"] for r in matches})==1
                and all(r["result"]=="test task returns independent busy control" for r in matches)
                and probes and probes[-1][0].decode()==matches[0]["boot"],"busy worker lost progress")
        elapsed=time.monotonic()-launched
        require(elapsed>=75, "U5 control did not run the long backlog")
        return dict(tasks=ids,boot=matches[0]["boot"],ready_seconds=round(ready_after,2),drained_seconds=round(elapsed,2))
    finally:
        f.file.write_bytes(original)
        f.compose("up","--no-deps","--no-build","--force-recreate","--wait","-d","worker")


def startup_negatives(f, forbidden):
    """Run product admission with disposable targets and no network."""
    f.verify()
    outputs = {}
    def refused(name,image,entry,args,mounts,env,diagnostic):
        command = ["run","--rm","--pull","never","--network","none","--label",f"{LABEL}={f.token}"]
        for arg in mounts:
            command += ["--mount",arg]
        for k,v in env.items():
            command += ["-e",k+"="+v]
        p = docker(*command,"--entrypoint",entry,image,*args,check=False)
        require(p.returncode and diagnostic in p.stderr+p.stdout,"unexpected startup result: "+name)
        require(all(word not in p.stderr+p.stdout for word in forbidden),name+" leaked a fixture value")
        outputs[name]=p.returncode

    for name, identity, when in (("stale_worker","current","old"),("prior_worker","old","now")):
        script = ("from app.worker import READY,pid1_start; import time; "
                  "READY.write_text(str(" + ("pid1_start()" if identity=="current" else "'old'") + ")+' '+str("
                  + ("time.monotonic()-60" if when=="old" else "time.monotonic()") + "))")
        p = docker("run","--rm","--network","none","--pull","never","--entrypoint","sh",f.image,
                   "-ec",'python -c "$1"; exec python -m app.worker health',"fixture",script,check=False)
        require(p.returncode==1 and not p.stderr,"stale worker falsely ready")
        outputs[name]=1
    root=base.ROOT
    def bind(source,target):
        return f"type=bind,src={source},dst={target},readonly"
    def store(key,dest,readonly=False):
        return f"type=volume,src={f.store(key)},dst={dest}" + (",readonly" if readonly else "")
    empty = f.directory/"empty"
    empty.mkdir()
    nginx = [bind(root/"nginx/start.sh","/start"),bind(root/"nginx/nginx.conf","/etc/nginx/nginx.conf"),
             bind(root/"nginx/conf.d","/etc/nginx/conf.d")]
    refused("missing_tls",NGINX,"sh",["/start"],nginx+[bind(empty,"/run/supero-tls")],{"SUPERO_NGINX_TLS":"on"},b"certificate")
    from u7_stack import checked
    (empty/"fullchain.pem").write_bytes((f.tls/"fullchain.pem").read_bytes())
    checked(["openssl","genrsa","-out",str(empty/"privkey.pem"),"2048"])
    refused("mismatched_tls",NGINX,"sh",["/start"],nginx+[bind(empty,"/run/supero-tls")],{"SUPERO_NGINX_TLS":"on"},b"key values mismatch")
    refused("wrong_media",f.image,"sh",["/start","true"],[bind(root/"scripts/start-media.sh","/start"),
                store("videos","/app/app/images"),store("images","/app/app/videos")],
                {"SUPERO_IMAGES_VOLUME":f.stores["images"],"SUPERO_VIDEOS_VOLUME":f.stores["videos"]},b"unverified images")
    refused("wrong_admin_store",PGADMIN,"/venv/bin/python3",["/start.py"],
            [bind(root/"pgadmin/start.py","/start.py"),store("images","/var/lib/pgadmin")],
            {"SUPERO_PGADMIN_VOLUME":f.stores["admin"]},b"pgAdmin startup refused")
    # This separate writable fixture has the correct marker, a valid settings DB
    # and zero active administrators. Leave the qualified admin volume intact.
    import sqlite3
    unowned = f.directory/"inactive-admin"
    unowned.mkdir(mode=0o777)
    unowned.chmod(0o777)
    marker = unowned/".supero-store"
    marker.write_text("pgadmin:wrong-fixture-store\n")
    db = unowned/"pgadmin4.db"
    # The isolated stock store is backed up via SQLite while the service is stopped.
    # Copy only into the new host fixture, never mutate the source database.
    f.compose("stop","pgadmin")
    try:
        docker("run","--rm","--network","none","--pull","never","--mount",store("admin","/var/lib/pgadmin",True),
               "--mount",f"type=bind,src={unowned},dst=/copy","--entrypoint","/venv/bin/python3",PGADMIN,"-c",
               "import sqlite3; src=sqlite3.connect('file:/var/lib/pgadmin/pgadmin4.db?mode=ro',uri=True); "
               "dst=sqlite3.connect('/copy/pgadmin4.db'); src.backup(dst); dst.close(); src.close()")
        wrong_target = [bind(root/"pgadmin/start.py","/start.py"),f"type=bind,src={unowned},dst=/var/lib/pgadmin"]
        refused("wrong_writable_admin",PGADMIN,"/venv/bin/python3",["/start.py"],wrong_target,
                {"SUPERO_PGADMIN_VOLUME":f.stores["admin"]},b"pgAdmin startup refused")
        marker.write_text("pgadmin:"+f.stores["admin"]+"\n")
        with sqlite3.connect(db) as copy:
            copy.execute("UPDATE user SET active=0")
            assert copy.execute("PRAGMA quick_check").fetchone()==("ok",)
        db.chmod(0o666)
        refused("no_active_admin",PGADMIN,"/venv/bin/python3",["/start.py"],
                [bind(root/"pgadmin/start.py","/start.py"),f"type=bind,src={unowned},dst=/var/lib/pgadmin"],
                {"SUPERO_PGADMIN_VOLUME":f.stores["admin"]},b"pgAdmin startup refused")
    finally:
        f.compose("up","-d","--no-deps","--wait","pgadmin")
    refused("wrong_pg_admission",u6.PG19,"sh",["/start","postgres"],
            [bind(root/"postgres/start-verified.sh","/start"),store("images","/run/supero-admission",readonly=True),
             f"type=volume,src={f.cluster.volume},dst=/var/lib/postgresql,readonly"],
            {"SUPERO_PG_VOLUME":f.cluster.volume,"SUPERO_PG_ADMISSION_VOLUME":f.stores["images"],"POSTGRES_DB":f.cluster.db},
            b"PostgreSQL startup refused")
    return outputs
