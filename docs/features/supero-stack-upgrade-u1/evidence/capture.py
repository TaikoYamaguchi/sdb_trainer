from test_safety import require_test_target, assert_test_engine
require_test_target()
import contextlib
import datetime
import io
import json
from app.main import app
from app.db.session import engine, SessionLocal
from app.db.models import User
from app.core.security import get_password_hash
from fastapi.testclient import TestClient

output = {}
with contextlib.redirect_stdout(io.StringIO()):
    assert_test_engine(engine)
    with TestClient(app, raise_server_exceptions=False) as client:
        def capture(name, method, path, **kwargs):
            response = client.request(method, path, **kwargs)
            try:
                value = response.json()
            except ValueError:
                value = response.text
            output[name] = dict(status=response.status_code, body=value)
            return response
        capture("openapi", "GET", "/api")
        capture("root", "GET", "/api/v1")
        capture("removed_me", "GET", "/api/v1/users/me")
        capture("removed_item", "GET", "/api/v1/users/123")
        capture("invalid_workout", "PUT", "/api/workout", json={"id":"wrong","user_email":"example@example.invalid","routinedatas":[]})
        capture("workout_required", "PUT", "/api/workout", json={})
        capture("protected_list_anonymous","GET","/api/v1/users")
        capture("history_page_empty","GET","/api/histories/100")
        email = "u1-contract@example.invalid"
        with SessionLocal() as db:
            assert_test_engine(db.get_bind())
            db.add(User(email=email,hashed_password=get_password_hash("fixture-only"), username="fixture",nickname="fixture",height=165,weight=65,height_unit="cm",weight_unit="kg",level=1,point=0,created_at=datetime.datetime(2026,1,2,3,4,5),history_cnt=0,comment_cnt=0,is_active=True,is_superuser=True,like=[],dislike=[],liked=[],disliked=[],favor_exercise=[],selfIntroduce="",body_stats={},image=""))
            db.commit()
        login=client.post("/api/token",data={"username":email,"password":"fixture-only"})
        output["login"]={"status":login.status_code,"keys":sorted(login.json()),"token_type":login.json().get("token_type")}
        if login.status_code==200:
            header={"Authorization":"Bearer "+login.json()["access_token"]}
            capture("protected_list_admin","GET","/api/v1/users",headers=header)
        workout=dict(user_email=email,id="0",routinedatas=json.dumps([{"sets":[2,1]}],separators=(",",":")))
        response=capture("create_workout","POST","/api/workoutcreate",json=workout)
        if response.status_code==200:
            workout["id"]=response.json()["id"]
            capture("read_workout","GET","/api/workout/"+email)
            workout["routinedatas"]=[{"sets":[1,2]},{"sets":[]}]
            capture("update_workout","PUT","/api/workout",json=workout)
            capture("delete_workout","DELETE","/api/workout/"+str(workout["id"]))
        capture("missing_workout","DELETE","/api/workout/400")
print(json.dumps(output,ensure_ascii=False,sort_keys=True))
