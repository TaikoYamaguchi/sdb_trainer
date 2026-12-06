"""Synthetic fault points for the U5 prefork feasibility probe."""
import os
import time
from pathlib import Path

from app.core.celery_app import celery_app

celery_app.conf.update(
    broker_transport_options={"visibility_timeout": 12},
    worker_cancel_long_running_tasks_on_connection_loss=True,
    worker_prefetch_multiplier=1,
)


class BeforeEffect(Exception):
    pass


@celery_app.task(name="app.tasks.broker_fixture", bind=True, acks_late=True,
                 reject_on_worker_lost=True, acks_on_timeout=True,
                 autoretry_for=(BeforeEffect,), retry_backoff=1, retry_jitter=False,
                 retry_kwargs={"max_retries": 2})
def fixture(self, action):
    if action == "outage" and not self.request.delivery_info.get("redelivered"):
        time.sleep(180)
        raise RuntimeError("missed disconnect")
    if action == "child-loss" and not self.request.delivery_info.get("redelivered"):
        os._exit(7)
    if action == "time-limit":
        time.sleep(90)
        raise RuntimeError("missed hard limit")
    if action == "retry" and self.request.retries < 2:
        raise BeforeEffect("synthetic pre-effect failure")
    if action == "hold":
        for _ in range(300):
            if Path("/tmp/drain-release").exists():
                break
            time.sleep(0.1)
        else:
            raise RuntimeError("drain barrier timed out")
    return "completed " + action
