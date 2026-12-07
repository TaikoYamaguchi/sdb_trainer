"""FCM HTTP v1. The durable caller owns every retry of a send request."""
from dataclasses import dataclass
from datetime import datetime, timedelta, timezone
from email.utils import parsedate_to_datetime
import re

from test_safety import require_test_target, test_mode

if test_mode():
    require_test_target()


@dataclass(frozen=True)
class SendResult:
    outcome: str
    reason: str
    retry_at: datetime | None = None


def retry_after(value):
    if not value:
        return None
    try:
        if value.isascii() and value.isdecimal():
            return datetime.now(timezone.utc) + timedelta(seconds=int(value))
        parsed = parsedate_to_datetime(value)
        return parsed.astimezone(timezone.utc) if parsed.tzinfo else None
    except (TypeError, ValueError, OverflowError):
        # A delay beyond the clock's range must never become an immediate retry.
        return datetime.max.replace(tzinfo=timezone.utc) if value.isdecimal() else None


def post_message(url, bearer, message):
    if test_mode():
        require_test_target()
        from urllib.parse import urlsplit
        target = urlsplit(url)
        if (bearer != "synthetic" or target.scheme != "http"
                or target.hostname != "127.0.0.1" or target.port is None
                or not 1024 <= target.port <= 65535
                or url != f"http://127.0.0.1:{target.port}/v1/projects/u5/messages:send"):
            raise RuntimeError("G0: external FCM transport disabled")
    import requests

    with requests.Session() as session:
        session.trust_env = False
        # A plain Session has zero adapter retries and no OAuth response hook.
        try:
            response = session.post(url, json={"message": message},
                                    headers={"Authorization": "Bearer " + bearer},
                                    timeout=(3, 8), allow_redirects=False)
        except requests.ConnectTimeout:
            return SendResult("retryable", "connect_timeout")
        except requests.RequestException:
            return SendResult("unknown", "transport")
        code = response.status_code
        delay = retry_after(response.headers.get("Retry-After"))
        if code == 200:
            try:
                name = response.json()["name"]
            except (ValueError, KeyError, TypeError):
                name = None
            if isinstance(name, str) and re.fullmatch(r"projects/[^/]+/messages/[^/]+", name):
                return SendResult("accepted", "acknowledged")
            return SendResult("unknown", "invalid_ack", delay)
        if code in (401, 429):
            return SendResult("retryable", f"http_{code}", delay)
        if code in (400, 403, 404):
            return SendResult("permanent", f"http_{code}")
        return SendResult("unknown", f"http_{code}", delay)


def send_message(message):
    if test_mode():
        require_test_target()
        raise RuntimeError("G0: Firebase sends disabled in disposable baseline")
    from firebase_admin import credentials
    from google.auth.transport.requests import Request

    # Reuse the registered service account. Token refresh cannot resend the FCM POST.
    try:
        identity = credentials.Certificate("./app/core/serviceAccountKey.json")
        credential = identity.get_credential()
        credential.refresh(Request())
    except Exception:
        return SendResult("retryable", "authorization_before_send")
    url = f"https://fcm.googleapis.com/v1/projects/{identity.project_id}/messages:send"
    return post_message(url, credential.token, message)
