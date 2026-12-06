from test_safety import require_test_target, assert_test_engine

require_test_target()

from datetime import datetime
import pytest
from fastapi import Request
from sqlalchemy.orm import Session, sessionmaker
from fastapi.testclient import TestClient
from app.db.session import Base, get_db, engine, SessionLocal
from app.db import models
from app.main import app

# Generated with passlib 1.7.4 and bcrypt 4.3.0 inside the guarded pre-upgrade image.
LEGACY_HASH = "$2b$12$7zCvtB64miigE0P5j9IHLeLX29ck/X18.3DcbAOngvDakFhxSdZtS"


@pytest.fixture(scope="session", autouse=True)
def create_test_db():
    assert_test_engine(engine)
    assert_test_engine(SessionLocal.kw["bind"])
    Base.metadata.create_all(engine)
    try:
        yield
    finally:
        assert_test_engine(engine)
        Base.metadata.drop_all(engine)
        engine.dispose()


@pytest.fixture
def test_db(create_test_db):
    assert_test_engine(engine)
    with engine.connect() as connection:
        transaction = connection.begin()
        try:
            with Session(
                bind=connection,
                join_transaction_mode="create_savepoint",
                expire_on_commit=False,
            ) as session:
                yield session
        finally:
            transaction.rollback()


@pytest.fixture
def client(test_db):
    bind = test_db.get_bind()
    assert_test_engine(bind)
    factory = sessionmaker(
        bind=bind, autoflush=False, join_transaction_mode="create_savepoint"
    )
    original_factory = app.state.session_factory
    original = dict(app.dependency_overrides)

    def guarded_test_db(request: Request):
        db = get_db(request)
        assert db.get_bind() is bind
        return db

    app.state.session_factory = factory
    app.dependency_overrides[get_db] = guarded_test_db
    try:
        with TestClient(app) as test_client:
            yield test_client
    finally:
        app.dependency_overrides.clear()
        app.dependency_overrides.update(original)
        app.state.session_factory = original_factory


@pytest.fixture
def test_password():
    return "synthetic-u1-password"


def make_user(test_db, email, admin=False):
    name = email.split("@")[0]
    user = models.User(
        email=email,
        hashed_password=LEGACY_HASH,
        username=name,
        nickname=name,
        height=165,
        weight=65,
        height_unit="cm",
        weight_unit="kg",
        level=1,
        point=0,
        created_at=datetime(2026, 1, 2, 3, 4, 5),
        image="",
        is_active=True,
        is_superuser=admin,
        isMan=True,
        like=[],
        dislike=[],
        liked=[],
        disliked=[],
        favor_exercise=[],
        selfIntroduce="",
        body_stats={},
        history_cnt=0,
        comment_cnt=0,
    )
    test_db.add(user)
    test_db.commit()
    return user


@pytest.fixture
def test_user(test_db):
    return make_user(test_db, "user@example.invalid")


@pytest.fixture
def test_superuser(test_db):
    return make_user(test_db, "admin@example.invalid", True)


def login_headers(client, user, password):
    response = client.post(
        "/api/token", data={"username": user.email, "password": password}
    )
    assert response.status_code == 200
    return {"Authorization": "Bearer " + response.json()["access_token"]}


@pytest.fixture
def user_token_headers(client, test_user, test_password):
    return login_headers(client, test_user, test_password)


@pytest.fixture
def superuser_token_headers(client, test_superuser, test_password):
    return login_headers(client, test_superuser, test_password)
