from test_safety import (
    assert_test_engine,
    guarded_connect,
    require_test_target,
    test_mode,
)

if test_mode():
    require_test_target()

from fastapi import Request
from sqlalchemy import create_engine, event
from sqlalchemy.engine import make_url
from sqlalchemy.orm import declarative_base, sessionmaker

from app.core import config

url = make_url(config.SQLALCHEMY_DATABASE_URI)
if url.drivername == "postgresql":
    url = url.set(drivername="postgresql+psycopg2")
engine = create_engine(url, pool_pre_ping=True, pool_size=20, pool_recycle=500, max_overflow=20)

if test_mode():
    assert_test_engine(engine)

    @event.listens_for(engine, "do_connect")
    def guard_connect(dialect, connection_record, cargs, cparams):
        return guarded_connect(engine, dialect, cargs, cparams)


SessionLocal = sessionmaker(autoflush=False, bind=engine)
Base = declarative_base()


def get_db(request: Request):
    db = request.state.db
    assert_test_engine(db.get_bind())
    return db
