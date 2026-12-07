"""Runs inside the isolated application container. Every HTTP origin is internal."""
import hashlib
import io
import json
import os
from pathlib import Path
from urllib.parse import urljoin
import re
import sys

from PIL import Image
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
    ports = {"dev":(28000,28443),"prod":(8000,443)}[os.environ["U7_OVERLAY"]]
    redirects = []
    for origin,port in zip(("http://nginx/api", api), ports):
        response = request("GET", origin + "/v1", params={"fixture":marker})
        assert response.status_code == 200 and response.json() == {"message":"hello from Backend"}
        authority = f"nginx:{port}"
        slash = request("GET",origin+"/v1/",headers={"Host":authority},allow_redirects=False)
        public = origin.replace("//nginx","//"+authority)
        assert slash.status_code in (301,307,308)
        assert urljoin(public+"/v1/",slash.headers["location"])==public+"/v1"
        redirects.append(slash.headers["location"])
    return {"http":200,"tls":200,"slash_redirects":redirects}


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


def upload_image():
    email = "image-" + os.environ["SUPERO_TEST_RUN_ID"] + "@example.invalid"
    profile = dict(email=email,password=marker,username="runner",nickname="image",height=170,weight=62,
                   height_unit="cm",weight_unit="kg",image="",phone_number="fixture",isMan=True,
                   body_stats={},selfIntroduce="",favor_exercise=[])
    assert request("POST",api+"/usercreate",json=profile).status_code==200
    auth = request("POST",api+"/token",data=dict(username=email,password=marker))
    auth.raise_for_status()
    headers = {"Authorization":"Bearer "+auth.json()["access_token"]}
    buffer = io.BytesIO()
    Image.new("RGB",(1000,500),(1,2,3)).save(buffer,format="PNG")
    files = {"file":("fixture.png",buffer.getvalue(),"image/png")}
    assert request("POST",api+"/temp/images",files=files).status_code==401
    response = request("POST",api+"/temp/images",files=files,headers=headers)
    response.raise_for_status()
    reference = response.json()["image"]
    image_id = int(reference.rstrip("/").split("/")[-1])
    read = request("GET",api+f"/images/{image_id}")
    read.raise_for_status()
    assert Image.open(io.BytesIO(read.content)).size==(900,450)
    return dict(id=image_id,reference_sha256=hashlib.sha256(reference.encode()).hexdigest(),
                sha256=hashlib.sha256(read.content).hexdigest())


def retrieve(data):
    r = request("GET",api+"/videos/"+data["name"])
    assert r.status_code == 200 and hashlib.sha256(r.content).hexdigest()==data["sha256"]
    return {"retrieved":len(r.content)}


def admin_session(create):
    path = "/browser/server/obj/1/"
    def login_form():
        page = request("GET",admin+"/login")
        token = re.search(r'"csrfToken"\s*:\s*"([^"]+)"',page.text).group(1)
        route = re.search(r'"loginUrl"\s*:\s*"([^"]+)"',page.text).group(1)
        assert route == "/authenticate/login"
        client.headers["X-pgA-CSRFToken"] = token
        return route,token

    route,token = login_form()
    denied = request("GET",admin+path,allow_redirects=False)
    assert denied.status_code in (302,401,403), ("anonymous",denied.status_code)
    for password,valid in ((marker,False),(os.environ["U7_PASSWORD"],True)):
        route,token = login_form()
        login = request("POST",admin+route,data={"email":"reviewer@example.com","password":password,"csrf_token":token,"language":"en"})
        if valid:
            assert login.url.endswith("/browser/"), "expected authenticated browser"
            util = request("GET",admin+"/browser/js/utils.js")
            csrf = re.search(r"\['csrf_token'\]\s*=\s*'([^']+)'",util.text).group(1)
            client.headers["X-pgA-CSRFToken"] = csrf
        else:
            assert not login.url.endswith("/browser/"), "invalid credential admitted"
            login_form()
        listing = request("GET",admin+path,allow_redirects=False)
        if valid:
            assert listing.status_code==200 and "json" in listing.headers.get("Content-Type",""), ("login",listing.status_code)
        else:
            assert listing.status_code in (302,401,403), ("invalid password",listing.status_code)
    token = os.environ["SUPERO_TEST_RUN_ID"]
    db = "supero_upgrade_test_"+token
    name = "fixture-"+token
    if create:
        r = request("POST",admin+path,json=dict(name=name,db=db,username="supero_test",host="supero-test-db-"+token,port=5432))
        assert r.status_code == 200 and r.json()["node"]["label"]==name, ("register",r.status_code)
    servers = request("GET",admin+path).json()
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
elif action == "upload_image":
    result = upload_image()
elif action == "read_image":
    data = json.loads(sys.argv[2])
    response = request("GET",api+"/images/"+str(int(data["id"])))
    assert response.status_code==200 and hashlib.sha256(response.content).hexdigest()==data["sha256"]
    profile = request("GET",api+"/user/image-"+os.environ["SUPERO_TEST_RUN_ID"]+"@example.invalid")
    reference = profile.json()["image"]
    assert hashlib.sha256(reference.encode()).hexdigest()==data["reference_sha256"]
    result = {"reference_sha256":data["reference_sha256"],"retrieved_sha256":data["sha256"]}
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
