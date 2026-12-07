import asyncio
from datetime import datetime, timedelta, timezone
from types import SimpleNamespace

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import event, select, text
from sqlalchemy.exc import SQLAlchemyError
from sqlalchemy.orm import Session

from app.db import models, schemas
from app.db import notification_delivery
from app.core.firebase import SendResult
from app.db.session import engine, get_db, SessionLocal
from app.main import app, db_session_middleware
from conftest import make_user


def fresh_session(test_db):
    return Session(
        bind=test_db.get_bind(), join_transaction_mode="create_savepoint"
    )


def history(email):
    return dict(
        user_email=email,
        nickname=email,
        exercises=[],
        new_record=0,
        workout_time=20,
        like=[],
        dislike=[],
        image=[],
        comment="",
    )


def test_late_delete_failure_and_success(
    client, test_db, test_user, test_superuser, user_token_headers
):
    email = test_user.email
    clock = datetime(2026, 1, 2)
    test_user.like = [test_superuser.email]
    test_superuser.liked = [email]
    test_db.add_all(
        [
            models.Workout(user_email=email, date=clock, routinedatas="[]"),
            models.Exercises(
                user_email=email,
                date=clock,
                exercises=[{"sets": [1, 2]}],
                modified_number=1,
            ),
            models.History(**history(email), date=clock, comment_length=0),
        ]
    )
    test_db.commit()

    def snapshot():
        with fresh_session(test_db) as fresh:
            return [
                [
                    tuple(getattr(row, c.key) for c in entity.__table__.columns)
                    for row in fresh.scalars(select(entity).order_by(entity.id))
                ]
                for entity in (
                    models.User,
                    models.Workout,
                    models.Exercises,
                    models.History,
                )
            ]

    before = snapshot()
    deletes = []

    def late_failure(conn, cursor, statement, params, context, many):
        if statement.lstrip().upper().startswith("DELETE FROM"):
            deletes.append(statement.split()[2])
            if len(deletes) == 2:
                raise SQLAlchemyError("synthetic late cleanup failure")

    event.listen(engine, "before_cursor_execute", late_failure)
    try:
        with TestClient(app, raise_server_exceptions=False) as observing:
            response = observing.delete(
                "/api/userDelete", headers=user_token_headers
            )
        assert response.status_code == 500
    finally:
        event.remove(engine, "before_cursor_execute", late_failure)
    assert deletes == ["workout", "exercises"] and snapshot() == before
    assert (
        client.delete("/api/userDelete", headers=user_token_headers).status_code
        == 200
    )
    with fresh_session(test_db) as fresh:
        assert fresh.scalars(select(models.User.email)).all() == [
            test_superuser.email
        ]
        assert fresh.get(models.User, test_superuser.id).liked == []
        for entity in (models.Workout, models.Exercises, models.History):
            assert fresh.scalars(select(entity)).all() == []


@pytest.mark.parametrize(
    "outcome", ["success", "handled", "exception", "cancel", "commit_failure"]
)
def test_request_transaction_lifecycle(outcome, monkeypatch):
    events = []
    db = SessionLocal()

    def commit():
        events.append("commit")
        if outcome == "commit_failure":
            raise SQLAlchemyError("synthetic commit failure")

    monkeypatch.setattr(db, "commit", commit)
    monkeypatch.setattr(db, "rollback", lambda: events.append("rollback"))
    monkeypatch.setattr(db, "close", lambda: events.append("close"))
    request = SimpleNamespace(
        app=SimpleNamespace(state=SimpleNamespace(session_factory=lambda: db)),
        state=SimpleNamespace(),
    )

    async def handler(request):
        assert get_db(request) is db
        if outcome == "exception":
            raise ValueError("serialization")
        if outcome == "cancel":
            raise asyncio.CancelledError()
        return SimpleNamespace(status_code=422 if outcome == "handled" else 200)

    if outcome in ("success", "handled"):
        asyncio.run(db_session_middleware(request, handler))
    else:
        with pytest.raises(
            {
                "cancel": asyncio.CancelledError,
                "exception": ValueError,
                "commit_failure": SQLAlchemyError,
            }[outcome]
        ):
            asyncio.run(db_session_middleware(request, handler))
    expected = {
        "success": ["commit", "close"],
        "commit_failure": ["commit", "rollback", "close"],
    }
    assert events == expected.get(outcome, ["rollback", "close"])


def test_response_validation_rolls_back_flushed_workout(
    client, test_db, monkeypatch
):
    from app.api.api_v1.routers import workout

    original = workout.create_workout

    def malformed(db, payload):
        original(db, payload)
        return {"id": "unusable"}

    monkeypatch.setattr(workout, "create_workout", malformed)
    with TestClient(app, raise_server_exceptions=False) as observing:
        result = observing.post(
            "/api/workoutcreate",
            json={
                "id": 0,
                "user_email": "bad@example.invalid",
                "routinedatas": [],
            },
        )
    assert result.status_code == 500
    with fresh_session(test_db) as fresh:
        assert fresh.scalars(select(models.Workout)).all() == []


def test_concurrent_requests_isolate_commits_and_binds():
    async def exercise():
        ready = asyncio.Event()
        entered = []

        async def run(index):
            request = SimpleNamespace(app=app, state=SimpleNamespace())

            async def handler(request):
                db = get_db(request)
                db.add(
                    models.Workout(
                        user_email=f"overlap{index}@example.invalid",
                        date=datetime(2026, 1, 2),
                        routinedatas=[index],
                    )
                )
                db.flush()
                entered.append(
                    (
                        id(db),
                        db.connection()
                        .execute(text("select pg_backend_pid()"))
                        .scalar_one(),
                    )
                )
                if len(entered) == 2:
                    ready.set()
                await asyncio.wait_for(ready.wait(), 5)
                return SimpleNamespace(status_code=200 if index == 1 else 400)

            return await db_session_middleware(request, handler)

        await asyncio.gather(run(1), run(2))
        assert (
            len(set(v[0] for v in entered))
            == len(set(v[1] for v in entered))
            == 2
        )

    try:
        asyncio.run(exercise())
        with SessionLocal() as fresh:
            assert fresh.scalars(
                select(models.Workout.user_email).where(
                    models.Workout.user_email.in_(
                        ["overlap1@example.invalid", "overlap2@example.invalid"]
                    )
                )
            ).all() == ["overlap1@example.invalid"]
    finally:
        with SessionLocal.begin() as db:
            db.query(models.Workout).filter(
                models.Workout.user_email.in_(
                    ["overlap1@example.invalid", "overlap2@example.invalid"]
                )
            ).delete()


@pytest.mark.parametrize(
    "case", ["anonymous", "mixed", "commit_failure", "delivery_failure"]
)
def test_history_notifications(client, test_db, test_user, case, monkeypatch):
    import threading

    email = "Anonymous" if case == "anonymous" else test_user.email
    recipient = make_user(test_db, "recipient@example.invalid")
    no_token = make_user(test_db, "empty@example.invalid")
    recipient.fcm_token = "synthetic-recipient"
    test_user.liked = [
        no_token.email,
        "absent@example.invalid",
        recipient.email,
    ]
    test_db.commit()
    sent = []
    delivered = threading.Event()

    def deliver(message):
        sent.append(
            (
                message["token"],
                message["notification"]["title"],
                message["notification"]["body"],
            )
        )
        delivered.set()
        if case == "delivery_failure":
            return SendResult("unknown", "synthetic_unavailable")
        return SendResult("accepted", "synthetic_ack")
    if case == "commit_failure":
        factory = app.state.session_factory

        def failing_factory():
            db = factory()

            def fail():
                raise SQLAlchemyError("synthetic commit failure")

            db.commit = fail
            return db

        monkeypatch.setattr(
            app, "state", SimpleNamespace(session_factory=failing_factory)
        )
    with TestClient(app, raise_server_exceptions=False) as observing:
        response = observing.post(
            "/api/historycreate",
            json=history(email),
            headers={"x-forwarded-for": "192.0.2.1"},
        )
        from sqlalchemy.orm import sessionmaker
        sessions = sessionmaker(bind=test_db.get_bind(), join_transaction_mode="create_savepoint")
        with sessions() as reading:
            ids = reading.scalars(select(models.PushIntent.id)).all()
        for intent_id in ids:
            notification_delivery.dispatch(intent_id, sessions=sessions, sender=deliver)
        if case in ("mixed", "delivery_failure"):
            assert delivered.wait(3)
    assert response.status_code == (500 if case == "commit_failure" else 200)
    with fresh_session(test_db) as fresh:
        rows = fresh.scalars(select(models.History.user_email)).all()
        assert rows == ([] if case == "commit_failure" else [email])
        assert fresh.get(models.User, test_user.id).history_cnt == int(
            case in ("mixed", "delivery_failure")
        )
    assert sent == (
        [
            (
                "synthetic-recipient",
                "user님이 운동을 완료했어요",
                "운동을 확인해보세요",
            )
        ]
        if case in ("mixed", "delivery_failure")
        else []
    )


def test_wire_coercion_and_datetime():
    for raw, expected in (("2", 2), (2.7, 2), (True, 1)):
        assert schemas.WorkoutCreate(id=raw, user_email=45).model_dump(
            exclude_unset=True
        ) == {"id": expected, "user_email": "45"}
    assert (
        schemas.WorkoutCreate(
            id=1, user_email="1", routinedatas=None
        ).model_dump(exclude_unset=True)["routinedatas"]
        is None
    )
    for zone in (None, timezone.utc, timezone(timedelta(hours=9))):
        moment = datetime(2026, 1, 2, 3, 4, 5, 123456, tzinfo=zone)
        assert (
            schemas.WorkoutOut(id=1, user_email="x", date=moment).model_dump(
                mode="json"
            )["date"]
            == moment.isoformat()
        )


def test_six_json_types_and_indexes(test_db):
    columns = {
        "user": "body_stats",
        "history": "exercises",
        "workout": "routinedatas",
        "exercises": "exercises",
        "famous": "routinedata",
        "notification": "content",
    }
    for table, column in columns.items():
        sql = text(
            "SELECT data_type FROM information_schema.columns WHERE table_schema='public' AND table_name=:t AND column_name=:c"
        )
        assert (
            test_db.execute(sql, {"t": table, "c": column}).scalar_one()
            == "json"
        )
        indexes = test_db.execute(
            text(
                "SELECT indexdef FROM pg_indexes WHERE schemaname='public' AND tablename=:t"
            ),
            {"t": table},
        ).scalars()
        assert all(
            "(" + column + ")" not in definition for definition in indexes
        )


def test_workout_database_roundtrip(client, test_db):
    email = "workout@example.invalid"

    def stored():
        with fresh_session(test_db) as db:
            return [
                (r.id, r.routinedatas)
                for r in db.scalars(
                    select(models.Workout).where(
                        models.Workout.user_email == email
                    )
                )
            ]

    value = '[{"운동":[2,1]}]'
    response = client.post(
        "/api/workoutcreate",
        json=dict(id="0", user_email=email, routinedatas=value),
    )
    assert response.status_code == 200
    workout_id = response.json()["id"]
    rejected = client.delete(f"/api/workout/{workout_id}.0")
    assert rejected.status_code == 422
    assert rejected.json() == {
        "detail": [
            {
                "loc": ["path", "id"],
                "msg": "value is not a valid integer",
                "type": "type_error.integer",
            }
        ]
    }
    assert stored() == [(workout_id, value)]
    assert client.get("/api/workout/" + email).json()["routinedatas"] == value
    for changed in ([{"세트": [3, 1]}, []], {"운동": [2, 1]}, None):
        assert (
            client.put(
                "/api/workout",
                json=dict(
                    id=str(workout_id), user_email=email, routinedatas=changed
                ),
            ).status_code
            == 200
        )
        assert stored() == [(workout_id, changed)]
        # An omitted field must keep the existing JSON value.
        assert (
            client.put(
                "/api/workout", json=dict(id=workout_id, user_email=email)
            ).status_code
            == 200
        )
        assert stored() == [(workout_id, changed)]
    assert client.delete("/api/workout/" + str(workout_id)).status_code == 200
    assert stored() == []


def test_multipart_resize_and_readback(
    client, test_db, test_user, user_token_headers
):
    import io
    from pathlib import Path
    from PIL import Image

    img = io.BytesIO()
    Image.new("RGB", (1000, 500), (1, 2, 3)).save(img, format="PNG")
    upload = {"file": ("sample.png", img.getvalue(), "image/png")}
    assert client.post("/api/temp/images", files=upload).status_code == 401
    response = client.post(
        "/api/temp/images", files=upload, headers=user_token_headers
    )
    assert response.status_code == 200
    with fresh_session(test_db) as db:
        image = db.scalars(select(models.TemporaryImage)).one()
        file = Path(image.image)
        try:
            profile = db.get(models.User, test_user.id)
            assert profile.image == response.json()["image"]
            assert str(image.id) == profile.image.rstrip("/").split("/")[-1]
            read = client.get("/api/images/" + str(image.id))
            assert read.content == file.read_bytes()
            with Image.open(io.BytesIO(read.content)) as resized:
                assert resized.size == (900, 450)
        finally:
            file.unlink(missing_ok=True)


@pytest.mark.parametrize("kind", ["histories", "interviews"])
def test_paginated_response_boundaries(client, test_db, kind):
    for i in range(23):
        email = f"p{i}@example.invalid"
        moment = datetime(2026, 1, 2)
        if kind == "histories":
            row = models.History(
                **history(email), date=moment, comment_length=0
            )
        else:
            row = models.Interview(
                user_email=email,
                user_nickname=email,
                title="title",
                content="body",
                tags=[],
                progress="open",
                like=[],
                date=moment,
                modified_number=0,
            )
        test_db.add(row)
    test_db.commit()
    entity = models.History if kind == "histories" else models.Interview
    expected = test_db.scalars(
        select(entity.id).order_by(entity.id.desc())
    ).all()
    first = client.get(f"/api/{kind}/{expected[0]+1}").json()
    second = client.get(f"/api/{kind}/{first[-1]['id']}").json()
    assert [obj["id"] for obj in first] == expected[:20]
    assert [obj["id"] for obj in second] == expected[20:]


def test_framework_validation_on_wire(client):
    malformed = client.put(
        "/api/workout",
        content="{",
        headers={"content-type": "application/json"},
    )
    assert malformed.status_code == 422
    assert malformed.json()["detail"] == [
        {
            "type": "json_invalid",
            "loc": ["body", 1],
            "msg": "JSON decode error",
            "input": {},
            "ctx": {
                "error": "Expecting property name enclosed in double quotes"
            },
        }
    ]
    for value in ("x", [0], [], [["id", "3"], ["user_email", "example"]]):
        response = client.put("/api/workout", json=value)
        assert response.status_code == 422
        assert response.json()["detail"] == [
            {
                "loc": ["body", key],
                "msg": "field required",
                "type": "value_error.missing",
            }
            for key in ("user_email", "id")
        ]


@pytest.mark.parametrize("failure", [False, True])
def test_non_request_write_owner(monkeypatch, failure):
    from app import initial_data
    from app.db.crud_workout import create_workout

    email = "standalone@example.invalid"

    def populate(db):
        create_workout(
            db,
            schemas.WorkoutCreate(
                user_email=email, id=0, routinedatas=["synthetic"]
            ),
        )
        if failure:
            raise ValueError("synthetic rollback")

    monkeypatch.setattr(initial_data, "populate", populate)
    try:
        if failure:
            with pytest.raises(ValueError, match="synthetic rollback"):
                initial_data.init()
        else:
            initial_data.init()
        with SessionLocal() as fresh:
            assert fresh.scalars(
                select(models.Workout.routinedatas).where(
                    models.Workout.user_email == email
                )
            ).all() == ([] if failure else [["synthetic"]])
    finally:
        with SessionLocal.begin() as db:
            db.query(models.Workout).filter(
                models.Workout.user_email == email
            ).delete()


@pytest.mark.parametrize("body", ["invalid", 3, [0]])
def test_plain_model_rejects_non_object_bodies(client, body):
    response = client.put("/api/exercise/all", json=body)
    assert response.status_code == 422
    assert response.json() == {
        "detail": [
            {
                "loc": ["body"],
                "msg": "value is not a valid dict",
                "type": "type_error.dict",
            }
        ]
    }
