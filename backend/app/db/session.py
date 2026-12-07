import time

from test_safety import (
    assert_test_engine,
    guarded_connect,
    require_test_target,
    test_mode,
)

GUARDED_ENGINE = test_mode()
if GUARDED_ENGINE:
    require_test_target()

from fastapi import Request
from psycopg2 import OperationalError
from sqlalchemy import create_engine, event
from sqlalchemy.engine import make_url
from sqlalchemy.orm import declarative_base, sessionmaker

from app.core import config

url = make_url(config.SQLALCHEMY_DATABASE_URI)
if url.drivername == "postgresql":
    url = url.set(drivername="postgresql+psycopg2")
engine = create_engine(url, pool_pre_ping=True, pool_size=20, pool_recycle=500, max_overflow=20)

if GUARDED_ENGINE:
    assert_test_engine(engine)

# Retry only opening a connection during a short server restart. Once a
# transaction begins, its queries and commit must never be replayed here.
@event.listens_for(engine, "do_connect")
def connect(dialect, connection_record, cargs, cparams):
    deadline = time.monotonic() + 5
    while True:
        try:
            if GUARDED_ENGINE:
                return guarded_connect(engine, dialect, cargs, cparams)
            return dialect.connect(*cargs, **cparams)
        except OperationalError as error:
            transient = any(message in str(error).lower() for message in (
                "connection refused", "server closed the connection unexpectedly",
                "database system is starting up", "database system is shutting down",
                "temporary failure in name resolution",
            ))
            if not transient or time.monotonic() >= deadline:
                raise
            time.sleep(0.2)


SessionLocal = sessionmaker(autoflush=False, bind=engine)
Base = declarative_base()


def get_db(request: Request):
    db = request.state.db
    assert_test_engine(db.get_bind())
    return db
