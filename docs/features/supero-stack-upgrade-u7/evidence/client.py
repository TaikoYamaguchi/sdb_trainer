"""Runs inside the isolated application container. Every HTTP origin is internal."""
import hashlib
import json
import os
from pathlib import Path
import re
import sys

import requests
from test_safety import require_test_target

require_test_target()
client = requests.Session()
client.trust_env = False
cert = Path("/tmp/supero-fixture-ca.pem")
cert.write_text(os.environ["U7_CA"])
client.verify = str(cert)
api = "https://nginx/api"
admin = "http://pgadmin"
marker = os.environ["U7_MARKER"]


def request(method, url, **kwargs):
    return client.request(method, url, timeout=75, **kwargs)


def root():
    for origin in ("http://nginx/api", api):
        response = request("GET", origin + "/v1", params={"fixture":marker})
        assert response.status_code == 200 and response.json() == {"message":"hello from Backend"}
    return {"http":200,"tls":200}


def upload():
    payload = b"u7-media"* (49 * 1024 * 1024 // 8)
    r = request("POST", api+"/temp/videos", files={"file":("sample.mp4",payload,"video/mp4")})
    assert r.status_code == 200, ("upload",r.status_code)
    row = r.json()
    name = Path(row["video"]).name
    assert re.fullmatch(r"[a-f0-9-]{36}\.mp4", name)
    fetched = request("GET", api+"/videos/"+name)
    assert fetched.status_code == 200 and fetched.content == payload
    over = request("POST",api+"/temp/videos",params={"fixture":marker}, data=b"x"*(50*1024*1024+1))
    assert over.status_code == 413
    return dict(row=row["id"],name=name,bytes=len(payload),sha256=hashlib.sha256(payload).hexdigest(),over=413)


def retrieve(data):
    r = request("GET",api+"/videos/"+data["name"])
    assert r.status_code == 200 and hashlib.sha256(r.content).hexdigest()==data["sha256"]
    return {"retrieved":len(r.content)}


def admin_session(create):
    path = "/browser/server/obj/1/"
    r = request("GET",admin+path,allow_redirects=False)
    assert r.status_code in (302,401,403), ("anonymous",r.status_code)
    for password,valid in ((marker,False),(os.environ["U7_PASSWORD"],True)):
        page = request("GET",admin+"/login")
        token = re.search(r'"csrfToken"\s*:\s*"([^"]+)"',page.text).group(1)
        request("POST",admin+"/login",data={"email":"reviewer@example.com","password":password,"csrf_token":token,"language":"en"})
        listing = request("GET",admin+path,allow_redirects=False)
        if valid:
            assert listing.status_code==200 and "json" in listing.headers.get("Content-Type",""), ("login",listing.status_code)
        else:
            assert listing.status_code in (302,401,403), ("invalid password",listing.status_code)
    util = request("GET",admin+"/browser/js/utils.js")
    csrf = re.search(r"\['csrf_token'\]\s*=\s*'([^']+)'",util.text).group(1)
    client.headers["X-pgA-CSRFToken"] = csrf
    token = os.environ["SUPERO_TEST_RUN_ID"]
    db = "supero_upgrade_test_"+token
    name = "fixture-"+token
    if create:
        r = request("POST",admin+path,json=dict(name=name,db=db,username="supero_test",host="supero-test-db-"+token,port=5432))
        assert r.status_code == 200 and r.json().get("success")==1, ("register",r.status_code,r.json().get("errormsg"))
    listing = request("GET",admin+path).json()
    servers = listing.get("response",listing.get("data",listing))
    if isinstance(servers,dict):
        servers = servers.get("result",servers)
    row, = [s for s in servers if s["name"]==name]
    sid = row["id"]
    r = request("POST",admin+f"/browser/server/connect/1/{sid}",json=dict(password="synthetic_only",save_password=0))
    assert r.status_code==200 and r.json().get("success")==1, ("database connect",r.status_code,r.json().get("errormsg"))
    r = request("GET",admin+f"/browser/database/get_databases/1/{sid}/")
    assert r.status_code==200 and db in r.json()["data"], ("database query",r.status_code)
    return dict(server_id=sid,registered_name=name,queried_database=db,anonymous_denied=True,incorrect_password_denied=True)


action = sys.argv[1]
if action == "root":
    result = root()
elif action == "upload":
    result = upload()
elif action == "retrieve":
    result = retrieve(json.loads(sys.argv[2]))
elif action in ("register","reconnect"):
    result = admin_session(action=="register")
elif action == "headers":
    response = request("GET",api+"/instrument?item=one",headers={"X-Forwarded-For":"192.0.2.1","X-Forwarded-Proto":"wrong"})
    observed = response.json()
    assert observed["path"]=="/api/instrument?item=one" and observed["scheme"]=="https"
    assert observed["host"]==observed["server"]=="nginx" and observed["real"]==observed["forwarded"]!="192.0.2.1"
    slow = request("GET",api+"/wait")
    assert slow.status_code==504, slow.status_code
    result = dict(headers=observed,timeout=slow.status_code)
else:
    raise ValueError("unexpected fixture action")
print(json.dumps(result))
