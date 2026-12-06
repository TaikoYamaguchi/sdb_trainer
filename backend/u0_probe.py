"""Positive import/DDL/provider proof, only inside the guarded disposable runner."""
from test_safety import require_test_target, assert_test_engine
require_test_target()

import json
import sys
from sqlalchemy import MetaData
import firebase_admin
from firebase_admin import credentials, messaging
import google.auth

counts = {'credential_read': 0, 'provider': 0}
ddl = []


def forbidden(*args, **kwargs):
    counts['provider'] += 1
    raise RuntimeError('G0: provider operation attempted')


for module, names in ((firebase_admin, ('initialize_app','get_app')),
                      (credentials, ('Certificate','ApplicationDefault')),
                      (messaging, ('send','send_all','send_multicast')),
                      (google.auth, ('default',))):
    for name in names:
        if hasattr(module, name):
            setattr(module, name, forbidden)


def audit(event, args):
    if event == 'open' and isinstance(args[0], (str, bytes)):
        name = str(args[0]).lower()
        if any(x in name for x in ('serviceaccount', '.env', '.pem', 'credentials.json')):
            counts['credential_read'] += 1
            raise RuntimeError('G0: credential file access attempted')


sys.addaudithook(audit)
for operation in ('create_all','drop_all'):
    original = getattr(MetaData, operation)
    def guarded(self, bind=None, *args, _original=original, _operation=operation, **kwargs):
        assert_test_engine(bind)
        ddl.append(_operation)
        return _original(self, bind, *args, **kwargs)
    setattr(MetaData, operation, guarded)

from app.main import app
assert ddl == ['create_all'], 'import DDL was not observed'
from app.core import security, sms
assert security.SECRET_KEY == 'u0_synthetic_jwt_key_not_for_real_accounts'
from app.core.firebase import send_message
for disabled in (send_message, sms.send_sms_find_user, sms.verification_user):
    try:
        disabled(object())
    except RuntimeError as exc:
        assert 'disabled' in str(exc)
    else:
        raise AssertionError('external provider was not disabled')

# Exercise real fixture lifecycle before pytest discovers any test modules.
import conftest
schema = conftest.create_test_db.__wrapped__()
next(schema)
transaction = conftest.test_db.__wrapped__(None)
session = next(transaction)
original_overrides = dict(app.dependency_overrides)
client = conftest.client.__wrapped__(session)
next(client)
assert app.dependency_overrides != original_overrides
client.close()
assert app.dependency_overrides == original_overrides
transaction.close()
schema.close()
assert ddl == ['create_all','create_all','drop_all']
assert not any(counts.values()), 'credential/provider effects detected'
print(json.dumps({'passed':True, 'ddl':ddl, 'all_ddl_targets_verified':True,
                  'counts':counts, 'synthetic_jwt':True,
                  'dependency_overrides_restored':True, 'disabled_providers':3}))
