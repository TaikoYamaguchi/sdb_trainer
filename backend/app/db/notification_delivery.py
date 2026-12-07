"""PostgreSQL owns notification identity, send slots and recovery deadlines."""
from datetime import timedelta
import re

from sqlalchemy.exc import OperationalError
from sqlalchemy import func, select, text, update

from app.core import firebase
from app.db.models import Comment, History, PushAttempt, PushIntent, User
from app.db.session import SessionLocal


def add_intent(db, kind, source_id, recipient, title, body, author_id=None):
    if recipient and recipient.fcm_token:
        db.add(PushIntent(kind=kind, source_id=source_id, recipient_id=recipient.id,
                          title=title, body=body, author_id=author_id))


def exclusive(db, user):
    return user.fcm_token and db.scalar(
        select(func.count()).select_from(User).where(User.fcm_token == user.fcm_token)
    ) == 1


def register_destination(db, recipient_id, token):
    # Serialize registrations even when two different accounts claim a new token.
    db.execute(text('LOCK TABLE "user" IN SHARE ROW EXCLUSIVE MODE'))
    user = db.get(User, recipient_id, populate_existing=True)
    user.fcm_token = token
    db.flush()
    if exclusive(db, user):
        db.execute(update(PushIntent).where(
            PushIntent.recipient_id == user.id, PushIntent.state == "held"
        ).values(state="pending", reason=None, publish_after=func.now()))
    return user


def destination(db, intent, now):
    if intent.expires_at and intent.expires_at <= now:
        return None, "expired"
    user = db.get(User, intent.recipient_id)
    if user is None or not user.is_active:
        return None, "recipient_ineligible"
    if intent.kind == "history":
        history = db.get(History, intent.source_id, with_for_update={"read": True, "nowait": True})
        author = db.get(User, intent.author_id)
        eligible = (history and history.isVisible and author and history.user_email == author.email
                    and user.email in (author.liked or []))
    else:
        comment = db.get(Comment, intent.source_id, with_for_update={"read": True, "nowait": True})
        history = (db.get(History, comment.history_id, with_for_update={"read": True, "nowait": True})
                   if comment else None)
        if intent.kind == "comment":
            eligible = history and history.user_email == user.email != comment.writer_email
        else:
            mention = re.search(r"@(\w+)", comment.content) if comment else None
            eligible = history and mention and mention.group(1) == user.nickname
    if not eligible:
        return None, "source_ineligible"
    if not exclusive(db, user):
        return None, "destination_held"
    return user.fcm_token, None


def finish_attempt(intent, attempts, result, now):
    attempt = attempts[-1]
    attempt.outcome = result.outcome
    attempt.reason = intent.reason = result.reason
    attempt.observed_at = now
    if result.outcome == "accepted":
        intent.state = "accepted"
    elif result.outcome == "permanent" or attempt.slot == 3:
        ambiguous = any(a.outcome == "unknown" for a in attempts)
        intent.state = "unknown" if ambiguous else "failed"
    else:
        delay = 60 if attempt.slot == 1 else 300
        earliest = now + timedelta(seconds=delay)
        intent.eligible_at = intent.publish_after = max(earliest, result.retry_at or earliest)


def load_attempts(db, intent):
    return list(db.scalars(select(PushAttempt).where(
        PushAttempt.intent_id == intent.id).order_by(PushAttempt.slot)))


def suppress(intent, reason, attempts):
    intent.reason = reason
    if reason == "destination_held":
        intent.state = "held"
    else:
        intent.state = "unknown" if any(a.outcome == "unknown" for a in attempts) else "suppressed"


def dispatch(intent_id, *, sessions=SessionLocal, sender=None):
    try:
        return _dispatch(intent_id, sessions, sender or firebase.send_message)
    except OperationalError as error:
        if getattr(error.orig, "pgcode", None) == "55P03":
            return "busy"
        raise


def _dispatch(intent_id, sessions, sender):
    with sessions.begin() as guard:
        acquired = guard.scalar(select(func.pg_try_advisory_xact_lock(974521, intent_id)))
        if not acquired:
            return "busy"
        # Never wait for a producer while holding a lock it needs to commit.
        # Keep these eligibility locks on the same connection across reservation.
        guard.execute(text('LOCK TABLE "user" IN SHARE MODE NOWAIT'))
        with sessions.begin() as db:
            intent = db.get(PushIntent, intent_id, with_for_update=True)
            if not intent or intent.state != "pending":
                return "inactive"
            now = db.scalar(select(func.clock_timestamp()))
            attempts = load_attempts(db, intent)
            if attempts and attempts[-1].outcome == "reserved":
                finish_attempt(intent, attempts, firebase.SendResult("unknown", "worker_lost"), now)
                return intent.state
            if intent.eligible_at > now:
                return "early"
            _, reason = destination(guard, intent, now)
            if reason:
                suppress(intent, reason, attempts)
                return intent.state
            slot = len(attempts) + 1
            db.add(PushAttempt(intent_id=intent.id, slot=slot))
        # The reservation survives process death and the DB rolls back an unfinished result.
        with sessions.begin() as db:
            intent = db.get(PushIntent, intent_id, with_for_update=True)
            attempts = load_attempts(db, intent)
            reserved = attempts[-1]
            if intent.state != "pending" or reserved.slot != slot or reserved.outcome != "reserved":
                return "superseded"
            now = db.scalar(select(func.clock_timestamp()))
            token, reason = destination(guard, intent, now)
            if reason:
                reserved.outcome, reserved.reason, reserved.observed_at = "unsent", reason, now
                suppress(intent, reason, attempts)
                if intent.state == "held" and slot == 3:
                    intent.state = "unknown" if any(a.outcome == "unknown" for a in attempts) else "failed"
                return intent.state
            message = {"token": token, "notification": {"title": intent.title, "body": intent.body}}
            result = sender(message)
            finish_attempt(intent, attempts, result, db.scalar(select(func.clock_timestamp())))
            return intent.state


def publish_due(publish, *, sessions=SessionLocal):
    with sessions.begin() as db:
        now = db.scalar(select(func.clock_timestamp()))
        due = db.scalars(select(PushIntent).where(
            PushIntent.state == "pending", PushIntent.publish_after <= now,
            PushIntent.eligible_at <= now
        ).order_by(PushIntent.publish_after, PushIntent.id).limit(32)
            .with_for_update(skip_locked=True)).all()
        for intent in due:
            publish(intent.id)
            intent.published_at = now
            intent.publish_after = now + timedelta(seconds=15)
        return len(due)
