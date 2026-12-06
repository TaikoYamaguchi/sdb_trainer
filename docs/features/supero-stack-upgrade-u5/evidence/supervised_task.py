"""Test-only, non-idempotent effect observed outside the Celery container filesystem."""
import json
import os
import time
from pathlib import Path

from app.core.celery_app import celery_app

celery_app.conf.update(broker_transport_options={"visibility_timeout": 12},
                       worker_cancel_long_running_tasks_on_connection_loss=True,
                       worker_prefetch_multiplier=1)


@celery_app.task(bind=True, acks_late=True, name="app.tasks.supervision_probe")
def exercise(self):
    redelivered = bool(self.request.delivery_info.get("redelivered"))
    def emit(event):
        with Path("/observations/events.jsonl").open("a") as stream:
            stream.write(json.dumps(dict(id=self.request.id, event=event, redelivered=redelivered,
                                         time=time.time(), pid=os.getpid())) + "\n")
            stream.flush()
            os.fsync(stream.fileno())

    emit("attempt")
    if not redelivered:
        time.sleep(8)
    emit("effect")
    return "recorded"
