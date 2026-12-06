"""Dependency-free G0 contract. Import before pytest, SQLAlchemy or app.main."""
__test__ = False  # infrastructure module, never a pytest test suite

import os
import re
from urllib.parse import urlsplit


class UnsafeTestTarget(RuntimeError):
    pass


def test_mode():
    return os.environ.get('SUPERO_TEST_MODE') == '1'


def require_test_target():
    token = os.environ.get('SUPERO_TEST_RUN_ID', '')
    if not test_mode() or not re.fullmatch(r'[a-f0-9]{12}', token):
        raise UnsafeTestTarget('G0: explicit test mode and 12-hex run identity required')
    expected = f'postgresql://supero_test:synthetic_only@supero-test-db-{token}:5432/supero_upgrade_test_{token}'
    actual = os.environ.get('DATABASE_URL', '')
    try:
        parsed = urlsplit(actual)
        valid = parsed.port == 5432 and parsed.hostname == f'supero-test-db-{token}'
    except ValueError:
        valid = False
    if not valid or actual != expected:
        raise UnsafeTestTarget('G0: database target is not the exact disposable run target')
    return expected


def assert_test_engine(engine):
    if test_mode():
        expected = require_test_target()
        expected = 'postgresql+psycopg2:' + expected.split(':', 1)[1]
        bind = getattr(engine, 'engine', engine)
        if bind.url.render_as_string(hide_password=False) != expected:
            raise UnsafeTestTarget('G0: engine/session bind differs from disposable run target')

def guarded_connect(engine, dialect, cargs, cparams):
    assert_test_engine(engine)
    target = urlsplit(require_test_target())
    expected = dict(host=target.hostname, dbname=target.path[1:], user=target.username,
                    password=target.password, port=target.port)
    if cargs or cparams != expected:
        raise UnsafeTestTarget("G0: DBAPI target differs from disposable run target")
    return dialect.connect(*cargs, **cparams)
