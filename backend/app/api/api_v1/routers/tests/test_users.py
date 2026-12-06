import pytest
from sqlalchemy import select
from sqlalchemy.orm import Session
from app.db import models


def test_get_users(client, test_superuser, superuser_token_headers):
    response = client.get("/api/v1/users", headers=superuser_token_headers)
    assert response.status_code == 200
    assert response.headers["Content-Range"] == "0-9/1"
    assert response.json() == [
        dict(
            id=test_superuser.id,
            email=test_superuser.email,
            username="admin",
            nickname="admin",
            height=165,
            weight=65,
            height_unit="cm",
            weight_unit="kg",
            image="",
            isMan=True,
            selfIntroduce="",
            favor_exercise=[],
            level=1,
            point=0,
            is_active=True,
            is_superuser=True,
            like=[],
            dislike=[],
            liked=[],
            disliked=[],
            history_cnt=0,
            comment_cnt=0,
            body_stats={},
            created_at="2026-01-02T03:04:05",
        )
    ]


def test_unauthenticated_routes(client):
    assert client.get("/api/v1/users").status_code == 401
    assert client.delete("/api/userDelete").status_code == 401


def test_unauthorized_routes(client, user_token_headers):
    assert (
        client.get("/api/v1/users", headers=user_token_headers).status_code
        == 403
    )


def test_retired_account_paths(
    client,
    test_db,
    test_user,
    test_superuser,
    user_token_headers,
    superuser_token_headers,
):
    def snapshot():
        with Session(
            bind=test_db.get_bind(), join_transaction_mode="create_savepoint"
        ) as fresh:
            return [
                tuple(
                    getattr(user, col.key)
                    for col in models.User.__table__.columns
                )
                for user in fresh.scalars(
                    select(models.User).order_by(models.User.id)
                )
            ]

    before = snapshot()
    for auth in ({}, user_token_headers, superuser_token_headers):
        paths = [("GET", "me")]
        paths.extend(
            (method, str(i))
            for method in ("GET", "PUT", "DELETE")
            for i in (test_user.id, 999999)
        )
        for method, suffix in paths:
            response = client.request(
                method, "/api/v1/users/" + suffix, headers=auth
            )
            assert response.status_code == 404 and response.json() == {
                "detail": "Not Found"
            }
    assert snapshot() == before


def test_current_account_get_edit_delete(
    client, test_db, test_user, test_superuser, user_token_headers
):
    email = test_user.email
    path = "/api/user/" + email
    current = client.get(path)
    assert current.status_code == 200 and current.json()["id"] == test_user.id
    changes = dict(
        username="changed",
        nickname="new",
        height=167,
        weight=69,
        height_unit="cm",
        weight_unit="kg",
    )
    edited = client.put(path, json=changes)
    assert edited.status_code == 200
    for key in changes:
        assert edited.json()[key] == changes[key]
    assert client.get(path).json() == edited.json()
    with Session(
        bind=test_db.get_bind(), join_transaction_mode="create_savepoint"
    ) as fresh:
        saved = fresh.get(models.User, test_user.id)
        assert all(
            getattr(saved, key) == value for key, value in changes.items()
        )
    deleted = client.delete("/api/userDelete", headers=user_token_headers)
    assert deleted.status_code == 200 and deleted.json()["email"] == email
    with Session(
        bind=test_db.get_bind(), join_transaction_mode="create_savepoint"
    ) as fresh:
        assert fresh.scalars(select(models.User.email)).all() == [
            test_superuser.email
        ]
