from test_safety import test_mode, require_test_target, assert_test_engine

if test_mode():
    require_test_target()

from sqlalchemy import create_engine, event
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker, scoped_session

from app.core import config

engine = create_engine(
    config.SQLALCHEMY_DATABASE_URI,pool_size=20,pool_recycle=500,max_overflow=20)
if test_mode():
    assert_test_engine(engine)

    @event.listens_for(engine, "do_connect")
    def guard_connect(dialect, connection_record, cargs, cparams):
        assert_test_engine(engine)
        # Prevent query/options or event listeners redirecting the DBAPI target.
        from urllib.parse import urlsplit
        target = urlsplit(require_test_target())
        if (cargs or set(cparams) - {'host', 'dbname', 'user', 'password', 'port'}
                or cparams != {'host': target.hostname, 'dbname': target.path[1:],
                               'user': target.username, 'password': target.password,
                               'port': target.port}):
            raise RuntimeError("G0: DBAPI target differs from disposable run target")

SessionLocal = scoped_session(sessionmaker(autocommit=False, autoflush=False, bind=engine))

Base = declarative_base()


# Dependency
def get_db():
    db = SessionLocal()
    try:
        assert_test_engine(db.get_bind())
        yield db
    finally:
        db.close()
