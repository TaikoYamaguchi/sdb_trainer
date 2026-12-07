"""Loaded in the G0 prefork worker only. Replace the identity and origin at the HTTP boundary."""
import os

from test_safety import require_test_target

require_test_target()
from app.core import firebase
from app.tasks import celery_app
import broker_trace  # Direct observation after actual Redis ACK and prefork task events.


def send(message):
    port = int(os.environ["U5_RECEIVER_PORT"])
    if not 1024 <= port <= 65535:
        raise ValueError("Invalid loopback fixture port")
    return firebase.post_message(f"http://127.0.0.1:{port}/v1/projects/u5/messages:send",
                                 "synthetic", message)


firebase.send_message = send
celery_app.conf.broker_transport_options = dict(celery_app.conf.broker_transport_options,
                                                visibility_timeout=12)
