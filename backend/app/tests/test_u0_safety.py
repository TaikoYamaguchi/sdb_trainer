"""Positive G0 checks: execute only in the independently reviewed disposable run."""
import asyncio
from types import SimpleNamespace

import pytest
from sqlalchemy import text
from app.db import session as db_session
from app.main import app, db_session_middleware
from test_safety import assert_test_engine


def test_real_session_targets(test_db):
    assert_test_engine(db_session.engine)
    assert_test_engine(test_db.get_bind().engine)
    assert_test_engine(db_session.SessionLocal.session_factory.kw['bind'])
    generator = db_session.get_db()
    db = next(generator)
    try:
        assert_test_engine(db.get_bind())
        assert db.execute(text('select current_database()')).scalar().startswith('supero_upgrade_test_')
    finally:
        generator.close()


def test_middleware_target_with_override(client, monkeypatch):
    from app import main
    original = main.SessionLocal
    seen = []

    def tracked():
        session = original()
        assert_test_engine(session.get_bind())
        seen.append(session)
        return session
    monkeypatch.setattr(main, 'SessionLocal', tracked)
    # Existing root assertion stays unchanged in test_main; here verify the DB path.
    assert app.dependency_overrides
    assert client.get('/api/v1').status_code == 200
    assert len(seen) == 1


def test_middleware_closes_on_exception(monkeypatch):
    from app import main
    closed = []
    real = db_session.SessionLocal()
    request = SimpleNamespace(state=SimpleNamespace())
    def close():
        closed.append(True)
    monkeypatch.setattr(real, 'close', close)
    monkeypatch.setattr(main, 'SessionLocal', lambda: real)
    async def fail(request):
        raise ValueError('synthetic request failure')
    with pytest.raises(ValueError, match='synthetic'):
        asyncio.run(db_session_middleware(request, fail))
    assert closed == [True]


def test_outer_transaction_rollback():
    from sqlalchemy.orm import Session
    with db_session.engine.connect() as connection:
        outer = connection.begin()
        session = Session(bind=connection, join_transaction_mode='create_savepoint')
        session.execute(text('create table u0_rollback_probe (value integer)'))
        session.execute(text('insert into u0_rollback_probe values (1)'))
        session.commit()
        session.close()
        outer.rollback()
        assert connection.execute(text("select to_regclass('u0_rollback_probe')")).scalar() is None


def test_firebase_send_disabled():
    from app.core.firebase import send_message
    with pytest.raises(RuntimeError, match='disabled'):
        send_message(object())
