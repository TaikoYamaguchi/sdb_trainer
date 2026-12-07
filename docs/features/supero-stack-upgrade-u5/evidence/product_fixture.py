"""Loaded in the G0 prefork worker only. Replace the identity and origin at the HTTP boundary."""
import os

from test_safety import require_test_target

require_test_target()
from app.core import firebase
from app.tasks import celery_app
import broker_trace  # Direct observation after actual Redis ACK and prefork task events.


def send(message):
    if message["token"].endswith("delayed"):
        import time
        time.sleep(3)
    port = int(os.environ["U5_RECEIVER_PORT"])
    if not 1024 <= port <= 65535:
        raise ValueError("Invalid loopback fixture port")
    return firebase.post_message(f"http://127.0.0.1:{port}/v1/projects/u5/messages:send",
                                 "synthetic", message)


firebase.send_message = send
celery_app.conf.broker_transport_options = dict(celery_app.conf.broker_transport_options,
                                                visibility_timeout=12)

from celery.signals import after_task_publish, before_task_publish, task_postrun


@after_task_publish.connect
def published(sender, headers, body, **unused):
    if sender == "app.tasks.deliver_notification":
        broker_trace.record("published", headers["id"], intent=body[0][1])


@before_task_publish.connect
def wait_at_publish(sender, **unused):
    barrier = os.environ.get("U5_PUBLISH_BARRIER")
    if not barrier or sender != "app.tasks.deliver_notification":
        return
    import time
    from pathlib import Path
    path = Path(barrier)
    path.touch()
    until = time.monotonic() + 45
    while not path.with_suffix(".release").exists():
        if time.monotonic() > until:
            raise TimeoutError("Lost fixture publication barrier")
        time.sleep(.01)


@task_postrun.connect
def hold_after_commit(task, args, **unused):
    if task.name == "app.tasks.deliver_notification":
        from pathlib import Path
        import time
        arm = Path(f"/tmp/u5-after-commit-{args[1]}")
        if arm.exists():
            arm.rename(arm.with_suffix(".done"))
            time.sleep(20)
