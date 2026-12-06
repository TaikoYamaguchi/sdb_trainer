"""Run on an empty, guarded disposable backend after its full test suite."""

from test_safety import require_test_target, assert_test_engine

require_test_target()

import contextlib
import datetime
import hashlib
import io
import json
from types import SimpleNamespace
from unittest.mock import patch
from PIL import Image
from fastapi.testclient import TestClient
from app.main import app
from app.db import crud, crud_workout, models
from app.db.session import engine, SessionLocal
from app.core import security
import jwt

assert_test_engine(engine)
clock = datetime.datetime(2026, 1, 2, 3, 4, 5, 123456)
email = "profile@example.invalid"
profile = dict(
    username="user",
    nickname="운동",
    image="",
    height=170,
    weight=70,
    height_unit="cm",
    weight_unit="kg",
    selfIntroduce="",
    favor_exercise=[],
    isMan=True,
    body_stats={},
    password="synthetic",
    phone_number="fixture",
    email=email,
)
data = {}


class FixedDate(datetime.datetime):
    @classmethod
    def utcnow(cls):
        return clock


def run(client):
    def wire(name, method, url, **kwargs):
        response = client.request(method, url, **kwargs)
        headers = {
            h: response.headers[h]
            for h in ("content-type", "www-authenticate", "content-range")
            if h in response.headers
        }
        if response.headers.get("content-type", "").startswith("image/"):
            body = hashlib.sha256(response.content).hexdigest()
        else:
            try:
                body = response.json()
            except ValueError:
                body = response.text
        if isinstance(body, dict) and "access_token" in body:
            body = {"keys": sorted(body), "token_type": body["token_type"]}
        data[name] = dict(
            status=response.status_code, headers=headers, body=body
        )
        return response

    wire("root", "GET", "/api/v1")
    wire("form_malformed", "POST", "/api/signup", data={"username": email})
    wire(
        "form_new",
        "POST",
        "/api/signup",
        data={"username": email, "password": "synthetic"},
    )
    wire("json_registration", "POST", "/api/usercreate", json=profile)
    wire(
        "form_duplicate",
        "POST",
        "/api/signup",
        data={"username": email, "password": "synthetic"},
    )
    wire("duplicate_nickname", "POST", "/api/usercreate", json=profile)
    wire(
        "duplicate_email",
        "POST",
        "/api/usercreate",
        json={**profile, "nickname": "other"},
    )
    login = wire(
        "login",
        "POST",
        "/api/token",
        data={"username": email, "password": "synthetic"},
    )
    auth = {"Authorization": "Bearer " + login.json()["access_token"]}
    wire(
        "wrong_password",
        "POST",
        "/api/token",
        data={"username": email, "password": "incorrect"},
    )
    wire("anonymous_list", "GET", "/api/v1/users")
    wire("regular_list", "GET", "/api/v1/users", headers=auth)
    wire("retired_me", "GET", "/api/v1/users/me", headers=auth)
    for method in ("GET", "PUT", "DELETE"):
        wire("retired_" + method, method, "/api/v1/users/1", headers=auth)
    png = io.BytesIO()
    Image.new("RGB", (4, 2), (17, 32, 64)).save(png, format="PNG")
    wire(
        "upload_denied",
        "POST",
        "/api/temp/images",
        files={"file": ("synthetic.png", png.getvalue(), "image/png")},
    )
    uploaded = wire(
        "upload",
        "POST",
        "/api/temp/images",
        headers=auth,
        files={"file": ("synthetic.png", png.getvalue(), "image/png")},
    )
    if uploaded.is_success:
        wire("image", "GET", "/api/images/1")
    workout = dict(id="0", user_email=email, routinedatas='[{"운동":[2,1]}]')
    created = wire("workout_create", "POST", "/api/workoutcreate", json=workout)
    workout["id"] = created.json()["id"]
    wire("workout_read", "GET", "/api/workout/" + email)
    wire(
        "workout_update",
        "PUT",
        "/api/workout",
        json={**workout, "routinedatas": [{"운동": [1, 2]}]},
    )
    wire("workout_delete", "DELETE", "/api/workout/" + str(workout["id"]))
    for name, body in (
        ("invalid", {"id": "bad", "user_email": email}),
        ("omitted", {}),
        ("null", {"id": None, "user_email": None}),
    ):
        wire("workout_" + name, "PUT", "/api/workout", json=body)
    with SessionLocal() as db:
        assert_test_engine(db.get_bind())
        for i in range(22):
            db.add(
                models.History(
                    user_email=f"page{i}@example.invalid",
                    nickname=f"p{i}",
                    exercises=[],
                    new_record=0,
                    date=clock,
                    workout_time=30,
                    like=[],
                    dislike=[],
                    image=[],
                    comment="",
                    comment_length=0,
                    isVisible=True,
                )
            )
        db.commit()
    page = wire("page_1", "GET", "/api/histories/1000")
    if page.is_success and page.json():
        wire("page_2", "GET", "/api/histories/" + str(page.json()[-1]["id"]))
    old_token = jwt.encode(
        {"sub": email, "permissions": "user", "exp": 2208988800},
        security.SECRET_KEY,
        algorithm="HS256",
    )
    data["fixed_bearer_sha256"] = hashlib.sha256(old_token.encode()).hexdigest()
    wire(
        "fixed_bearer",
        "GET",
        "/api/v1/users",
        headers={"Authorization": "Bearer " + old_token},
    )
    wire("self_delete", "DELETE", "/api/userDelete", headers=auth)
    # Preserve the exception class for the historical broken form without outputting its request.
    with TestClient(app) as raising_client:
        try:
            raising_client.post(
                "/api/signup",
                data={
                    "username": "new@example.invalid",
                    "password": "synthetic",
                },
            )
        except Exception as exc:
            data["new_form_exception"] = type(exc).__name__


with contextlib.redirect_stdout(io.StringIO()), TestClient(
    app, raise_server_exceptions=False
) as client:
    time_module = SimpleNamespace(
        datetime=FixedDate, timedelta=datetime.timedelta
    )
    with patch.object(crud, "datetime", time_module), patch.object(
        crud_workout, "datetime", time_module
    ):
        run(client)
print(json.dumps(data, ensure_ascii=False, sort_keys=True, indent=2))
