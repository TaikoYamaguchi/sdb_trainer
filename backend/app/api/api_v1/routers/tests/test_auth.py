import jwt
import pytest
from sqlalchemy import select
from sqlalchemy.orm import Session
from app.core import security
from app.db import models


def test_login(client, test_user, test_password):
    response = client.post(
        "/api/token",
        data={"username": test_user.email, "password": test_password},
    )
    assert response.status_code == 200
    token = response.json()
    assert set(token) == {"access_token", "token_type"}
    assert token["token_type"] == "bearer"
    claims = jwt.decode(
        token["access_token"], security.SECRET_KEY, algorithms=["HS256"]
    )
    assert claims["sub"] == test_user.email and claims["permissions"] == "user"


def test_signup(client, test_db):
    email = "profile@example.invalid"
    form = {"username": email, "password": "synthetic"}
    response = client.post("/api/signup", data=form)
    assert response.status_code == 422
    assert response.json() == {
        "detail": [
            {
                "loc": ["body"],
                "msg": "Submit a complete profile to /api/usercreate",
                "type": "value_error",
            }
        ]
    }
    with Session(
        bind=test_db.get_bind(), join_transaction_mode="create_savepoint"
    ) as fresh:
        assert fresh.scalars(select(models.User)).all() == []
    profile = dict(
        email=email,
        password=form["password"],
        username="runner",
        nickname="등록",
        height=170,
        weight=62,
        height_unit="cm",
        weight_unit="kg",
        image="",
        phone_number="fixture",
        isMan=True,
        body_stats={"point": [1, 2]},
        selfIntroduce="",
        favor_exercise=[],
    )
    registered = client.post("/api/usercreate", json=profile)
    assert registered.status_code == 200
    assert registered.json()["nickname"] == profile["nickname"]
    with Session(
        bind=test_db.get_bind(), join_transaction_mode="create_savepoint"
    ) as fresh:
        row = fresh.scalars(select(models.User)).one()
        for key in (
            "email",
            "username",
            "nickname",
            "height",
            "weight",
            "height_unit",
            "weight_unit",
            "phone_number",
            "body_stats",
        ):
            assert getattr(row, key) == profile[key]
        assert security.verify_password(form["password"], row.hashed_password)
    assert client.post("/api/token", data=form).status_code == 200
    for body, status, detail in (
        (profile, 404, "닉네임이 중복 됐습니다"),
        ({**profile, "nickname": "other"}, 403, "이메일이 중복 됐습니다"),
    ):
        duplicate = client.post("/api/usercreate", json=body)
        assert (duplicate.status_code, duplicate.json()) == (
            status,
            {"detail": detail},
        )


def test_resignup(client, test_db, test_user):
    duplicate = client.post(
        "/api/signup",
        data={"username": test_user.email, "password": "anything"},
    )
    assert duplicate.status_code == 409 and duplicate.json() == {
        "detail": "Account already exists"
    }
    assert duplicate.headers["www-authenticate"] == "Bearer"
    with Session(
        bind=test_db.get_bind(), join_transaction_mode="create_savepoint"
    ) as fresh:
        row = fresh.scalars(select(models.User)).one()
        assert (row.id, row.hashed_password, row.nickname) == (
            test_user.id,
            test_user.hashed_password,
            test_user.nickname,
        )


def test_wrong_password(client, test_user):
    response = client.post(
        "/api/token", data={"username": test_user.email, "password": "wrong"}
    )
    assert response.status_code == 401
    assert response.headers["www-authenticate"] == "Bearer"


def test_wrong_login(client):
    assert (
        client.post(
            "/api/token", data={"username": "missing", "password": "synthetic"}
        ).status_code
        == 401
    )


@pytest.mark.parametrize("stored", ["invalid", "$2b$12$broken"])
def test_malformed_hash(client, test_user, test_password, test_db, stored):
    test_user.hashed_password = stored
    test_db.commit()
    assert (
        client.post(
            "/api/token",
            data={"username": test_user.email, "password": test_password},
        ).status_code
        == 401
    )


@pytest.mark.parametrize(
    "claims",
    [
        None,
        {"exp": 1, "sub": "user@example.invalid", "permissions": "user"},
        {"sub": []},
        {"permissions": "user"},
        {"sub": "user@example.invalid", "permissions": []},
    ],
)
def test_invalid_bearer(client, test_user, claims):
    token = (
        "malformed"
        if claims is None
        else jwt.encode(claims, security.SECRET_KEY, algorithm="HS256")
    )
    response = client.get(
        "/api/v1/users", headers={"Authorization": "Bearer " + token}
    )
    assert response.status_code == 401
    assert response.json() == {"detail": "Could not validate credentials"}
    assert response.headers["www-authenticate"] == "Bearer"


def test_old_long_utf8_password(client, test_user, test_db):
    password = "가" * 23 + "abcd"
    # Synthetic fixture from the baseline passlib 1.7.4 / bcrypt 4.3.0 image.
    test_user.hashed_password = (
        "$2b$12$RE636hK9Vh60VHeRuXXu5uOhzVY0A2SHp4RslV3urzLSB0DW8gkcq"
    )
    test_db.commit()
    assert (
        client.post(
            "/api/token",
            data={"username": test_user.email, "password": password},
        ).status_code
        == 200
    )
    assert (
        client.post(
            "/api/token",
            data={"username": test_user.email, "password": "x" + password},
        ).status_code
        == 401
    )
    crossing = "a" * 71 + "운동"
    assert security.verify_password(
        crossing, security.get_password_hash(crossing)
    )
    from passlib.exc import PasswordValueError, PasswordSizeError

    with pytest.raises(PasswordValueError, match="does not allow NULL bytes"):
        security.get_password_hash(crossing + "\x00")
    with pytest.raises(PasswordSizeError):
        security.get_password_hash("a" * 4097)
