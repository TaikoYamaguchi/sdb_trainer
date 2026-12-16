"""Stdin to the verified disposable image only. Use the original seed and assertions."""
from test_safety import require_test_target
require_test_target()

from contextlib import ExitStack, closing
import hashlib
import json
from pathlib import Path
import conftest
from app.api.api_v1.routers.tests import test_comments

source = hashlib.sha256(Path(test_comments.__file__).read_bytes()).hexdigest()
assert source == 'de5d63408f88664d0816caec5f485e87fc948f5a6a016e72835ee0a313ef2f90'
fields = 'id history_id reply_id writer_email writer_nickname content'.split()
observations = {}
with ExitStack() as stack:
    def fixture(function, *args):
        return next(stack.enter_context(closing(function.__wrapped__(*args))))

    fixture(conftest.create_test_db)
    db = fixture(conftest.test_db, None)
    client = fixture(conftest.client, db)
    test_comments.test_per_history_comments_group_replies_and_exclude_other_histories(client, db)
    for suffix in ('', '/10', '/11', '/12'):
        path = '/api/comments' + suffix
        response = client.get(path)
        data = response.json()
        assert response.status_code == 200 and type(data) is list
        observations[path] = dict(status=response.status_code, observed_ids=[r['id'] for r in data],
                                  rows=[{k: r[k] for k in fields} for r in data],
                                  response_sha256=hashlib.sha256(response.content).hexdigest(),
                                  errors=[k for r in data for k in ('error', 'errors', 'detail') if k in r])
print(json.dumps(dict(source=source, observations=observations)))
