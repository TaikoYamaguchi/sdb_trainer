"""Correlate signed synthetic client writes with the real worker and durable send slots."""
import json
import os
from pathlib import Path
import secrets
import time

import requests
from sqlalchemy import select
from test_safety import require_test_target

require_test_target()
from conftest import make_user
from app.db.session import SessionLocal
from app.db.models import PushAttempt, PushIntent

prefix = "u9" + secrets.token_hex(6)
with SessionLocal() as db:
    author, follower, writer = [make_user(db, prefix + role + "@example.invalid")
                                for role in ("author", "follower", "writer")]
    author.liked = [follower.email]
    for user in (author, follower, writer):
        user.fcm_token = user.username
    db.commit()
    owners = {"history": follower.id, "comment": author.id, "mention": writer.id}
    destinations = {user.id: user.fcm_token for user in (author, follower, writer)}
    email, nick = author.email, author.nickname
    writer_email, writer_nick = writer.email, writer.nickname

http = requests.Session()
http.trust_env = False
ca = Path("/tmp/u9-push-api-ca.crt")
ca.write_text(os.environ["U9_API_CA"])
http.verify = str(ca)
api = "https://nginx/api"
def signed(identity):
    r = http.post(api + "/token", data={"username": identity, "password": "synthetic-u1-password"}, timeout=10)
    r.raise_for_status()
    return {"Authorization": "Bearer " + r.json()["access_token"]}

author_headers, writer_headers = signed(email), signed(writer_email)
history = http.post(api + "/historycreate", headers=author_headers, timeout=15,
                    json=dict(user_email=email, nickname=nick, exercises=[], new_record=0, workout_time=20,
                              like=[], dislike=[], image=[], comment=prefix))
history.raise_for_status()
history_id = history.json()["id"]
comment = http.post(api + "/comments", headers=writer_headers, timeout=15,
                    json=dict(history_id=history_id, reply_id=0, writer_email=writer_email,
                              writer_nickname=writer_nick, content="@" + writer_nick + " synthetic"))
comment.raise_for_status()
comment_id = comment.json()["id"]
refresh = http.get(api + "/history/" + email, headers=author_headers, timeout=15)
refresh.raise_for_status()
assert any(h["id"] == history_id and h["user_email"] == email and h["nickname"] == nick for h in refresh.json())
# CommentsAll.getCommentsAll uses the collection endpoint in the application.
comments = http.get(api + "/comments", headers=author_headers, timeout=15)
comments.raise_for_status()
assert any(c["id"] == comment_id and c["history_id"] == history_id and c["writer_email"] == writer_email and
           c["content"] == "@" + writer_nick + " synthetic" for c in comments.json())

# Also qualify the independently corrected per-history retrieval contract.
detail = http.get(api + "/comments/" + str(history_id), headers=author_headers, timeout=15)
detail_match = detail.status_code == 200 and any(
    c["id"] == comment_id and c["history_id"] == history_id and c["writer_email"] == writer_email
    and c["content"] == "@" + writer_nick + " synthetic" for c in detail.json()
)

due = time.monotonic() + 75
while True:
    with SessionLocal() as db:
        intents = list(db.scalars(select(PushIntent).where(PushIntent.recipient_id.in_(destinations))))
        if len(intents) == 3 and all(i.state == "accepted" for i in intents):
            assert {i.kind for i in intents} == {"history", "comment", "mention"}
            rows = []
            for i in intents:
                source = history_id if i.kind == "history" else comment_id
                assert i.source_id == source and i.recipient_id == owners[i.kind]
                slots = list(db.scalars(select(PushAttempt).where(PushAttempt.intent_id == i.id)))
                assert len(slots) == 1 and slots[0].slot == 1 and slots[0].outcome == "accepted"
                rows.append(dict(intent=i.id, source=source, kind=i.kind, recipient=i.recipient_id,
                                 destination=destinations[i.recipient_id], slots=1, outcome=i.state))
            break
    assert time.monotonic() < due, "incomplete intents on the joined stack"
    time.sleep(.3)
print(json.dumps(dict(history=history_id, comment=comment_id, refreshed_history=history_id,
                      refreshed_comment=comment_id, collection_status=comments.status_code,
                      detail_status=detail.status_code, detail_match=detail_match, intents=rows)))
