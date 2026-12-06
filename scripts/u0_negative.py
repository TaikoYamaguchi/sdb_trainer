#!/usr/bin/env python3
"""Run G0 rejection cases without pytest discovery or a DB dependency."""
import importlib.abc
import json
import os
from pathlib import Path
import runpy
import subprocess
import sys
import types

ROOT = Path(__file__).resolve().parents[1]
TOKEN = '012345abcdef'
URL = f'postgresql://supero_test:synthetic_only@supero-test-db-{TOKEN}:5432/supero_upgrade_test_{TOKEN}'


def child(entry, mode, token, url):
    os.environ.update(SUPERO_TEST_MODE=mode, SUPERO_TEST_RUN_ID=token, DATABASE_URL=url)
    sys.path.insert(0, str(ROOT / 'backend'))
    counters = dict(engine=0, connect=0, create=0, drop=0, app_main=0,
                    credential_read=0, provider=0)

    class ForbidEffects(importlib.abc.MetaPathFinder):
        def find_spec(self, fullname, path=None, target=None):
            if fullname == 'app.main':
                counters['app_main'] += 1
                raise AssertionError('app.main reached')
            if fullname.split('.')[0] in ('sqlalchemy', 'sqlalchemy_utils'):
                counters['engine'] += 1
                raise AssertionError('SQLAlchemy reached before rejection')
            if fullname.split('.')[0] in ('firebase_admin', 'google', 'twilio'):
                counters['provider'] += 1
                raise AssertionError('provider reached')
            if fullname == 'pytest':
                raise AssertionError('pytest reached before rejection')
    sys.meta_path.insert(0, ForbidEffects())

    def audit(event, args):
        if event == 'open' and isinstance(args[0], (str, bytes)):
            name = str(args[0]).lower()
            if any(x in name for x in ('serviceaccount', '.env', '.pem', 'credentials')):
                counters['credential_read'] += 1
                raise AssertionError('credential read reached')
    sys.addaudithook(audit)
    rejected = False
    try:
        if entry == 'conftest':
            runpy.run_path(str(ROOT / 'backend/conftest.py'))
        elif entry == 'config':
            import app.core.config
        elif entry == 'session':
            import app.db.session
        elif entry == 'firebase':
            from app.core.firebase import send_message
            try:
                send_message(object())
            except RuntimeError as exc:
                assert 'disabled' in str(exc)
            else:
                raise AssertionError('provider send did not fail closed')
        elif entry.startswith('dbapi_'):
            from test_safety import guarded_connect
            from urllib.parse import urlsplit
            target = urlsplit(URL)
            args = []
            kwargs = dict(host=target.hostname, dbname=target.path[1:], user=target.username,
                          password=target.password, port=target.port)
            engine_url = URL.replace('postgresql:', 'postgresql+psycopg2:', 1)
            if entry == 'dbapi_driver':
                engine_url = engine_url.replace('+psycopg2:', '+psycopg:')
            elif entry == 'dbapi_positional':
                args.append('redirect')
            else:
                kwargs[entry.removeprefix('dbapi_')] = 'invalid'
            bind = types.SimpleNamespace(url=types.SimpleNamespace(
                render_as_string=lambda **options: engine_url))
            def counted_connect(*args, **kwargs):
                counters['connect'] += 1
                raise AssertionError('DBAPI reached')
            guarded_connect(bind, types.SimpleNamespace(connect=counted_connect), args, kwargs)
        elif entry == 'bind':
            from test_safety import assert_test_engine
            class UnexpectedURL:
                def render_as_string(self, **kwargs):
                    return 'postgresql://unexpected/production'
            class Engine:
                url = UnexpectedURL()
            assert_test_engine(Engine())
    except RuntimeError as exc:
        from test_safety import UnsafeTestTarget
        if not isinstance(exc, UnsafeTestTarget):
            raise
        rejected = True
    expected_rejection = entry != 'firebase'
    ok = rejected == expected_rejection and not any(counters.values())
    print(json.dumps(dict(entry=entry, rejected=rejected, counters=counters, passed=ok)))
    return 0 if ok else 1


def main():
    if len(sys.argv) > 1 and sys.argv[1] == '--child':
        return child(*sys.argv[2:])
    cases = []
    bad_urls = ['', 'malformed', URL.replace('supero-test-db-'+TOKEN, 'localhost'),
                URL.replace('supero-test-db-'+TOKEN, 'example.com'),
                URL.replace('supero_upgrade_test_'+TOKEN, 'postgres'),
                URL.replace(TOKEN, 'aaaaaaaaaaaa'), URL + '?host=localhost',
                URL+'#fragment', URL.replace(':5432/', ':5433/'),
                URL.replace('synthetic_only', 'unexpected'), URL.replace('postgresql:', 'postgresql+psycopg:'),
                URL.replace('postgresql:', 'postgresql+psycopg2:')]
    for entry in ('conftest', 'config', 'session'):
        cases.extend((entry, '1', TOKEN, url) for url in bad_urls)
        cases.extend((entry, '1', token, URL) for token in ('', '../unsafe', 'ABCDEF123456'))
    cases.extend(('conftest', mode, TOKEN, URL) for mode in ('', '0', 'true'))
    cases.extend([('bind', '1', TOKEN, URL), ('firebase', '1', TOKEN, URL)])
    cases.extend(('dbapi_' + key, '1', TOKEN, URL)
                 for key in ('driver', 'host', 'dbname', 'user', 'password', 'port', 'options', 'positional'))
    results = []
    for case in cases:
        proc = subprocess.run([sys.executable, __file__, '--child', *case],
                              text=True, capture_output=True, cwd=ROOT,
                              env={k:v for k,v in os.environ.items() if k not in ('PYTHONPATH','PYTHONHOME')})
        if proc.returncode:
            # No URL or inherited environment is printed on failure.
            print(json.dumps({'passed': False, 'case': len(results), 'entry': case[0],
                              'exit_code': proc.returncode}))
            return 1
        result = json.loads(proc.stdout)
        results.append(result)
    print(json.dumps({'passed': True, 'cases': len(results), 'results': results}, indent=2))
    return 0


if __name__ == '__main__':
    sys.exit(main())
