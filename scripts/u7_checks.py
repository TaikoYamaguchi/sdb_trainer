"""Run observable U7 API, admin and recovery checks on an admitted Fixture."""
import concurrent.futures
import hashlib
import json
from pathlib import Path
import secrets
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
        p = docker("exec","-i","-e","U7_CA="+ca,"-e","U7_MARKER="+marker,"-e","U7_PASSWORD="+f.admin_password,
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
    f.compose("up","-d","--no-deps","--no-build","--force-recreate","--wait","pgadmin")
    require(client("reconnect")==admin,"admin account or registration changed")
    cids = {s:f.cid(s) for s in ("backend","nginx","postgres","worker")}
    nginx_started = base.inspect("container",cids["nginx"])["State"]["StartedAt"]
    before = address(cids["backend"])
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
    states = sessions()
    result["restart"] = {}
    # Probe the actual DB-backed route throughout a dependency restart. Count every response.
    for service in ("postgres","redis","worker"):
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
        row = client("retrieve",json.dumps(uploaded))
        check_row()
        result["restart"][service] = dict(seconds=round(time.monotonic()-started,3),during=codes,after=row)
    for _ in range(3):
        client("retrieve",json.dumps(uploaded))
    idle, transaction = sessions()
    require(transaction==0 and idle<=states[0]+2,"unreleased database sessions")
    result["connections"] = dict(before=states,after=[idle,transaction])
    result["fail_closed"] = startup_negatives(f)
    forbidden = [marker.encode(),f.admin_password.encode(),b"-----BEGIN PRIVATE KEY-----",u6.PASSWORD.encode()]
    for service in ("nginx","backend","worker","pgadmin","postgres","redis"):
        output = docker("logs",f.cid(service))
        require(all(word not in output.stdout+output.stderr for word in forbidden),service+" leaked a fixture value")
    for name in ("access","error"):
        output = docker("exec",f.cid("nginx"),"cat",f"/var/log/nginx/{name}.log").stdout
        require(all(word not in output for word in forbidden),"proxy log leaked a fixture value")
        if name=="access":
            require(b' 413 ' in output and b' 200 ' in output,"missing proxy evidence")
    return result


def startup_negatives(f):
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
        outputs[name]=p.returncode

    root=base.ROOT
    def bind(source,target):
        return f"type=bind,src={source},dst={target},readonly"
    def store(key,dest):
        return f"type=volume,src={f.store(key)},dst={dest},readonly"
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
    refused("wrong_pg_admission",u6.PG19,"sh",["/start","postgres"],
            [bind(root/"postgres/start-verified.sh","/start"),store("images","/run/supero-admission"),
             f"type=volume,src={f.cluster.volume},dst=/var/lib/postgresql,readonly"],
            {"SUPERO_PG_VOLUME":f.cluster.volume,"SUPERO_PG_ADMISSION_VOLUME":f.stores["images"],"POSTGRES_DB":f.cluster.db},
            b"PostgreSQL startup refused")
    return outputs
