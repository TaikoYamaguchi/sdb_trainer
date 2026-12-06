"""Test-only observer for Redis QoS calls and Celery events in either prefork worker."""
import json
import os
import time
from pathlib import Path

from celery import signals
from kombu.transport.redis import QoS

JOURNAL = Path("/tmp/broker-trace.jsonl")


def record(event, task_id, **details):
    row = dict(event=event, id=task_id, time=time.monotonic(), pid=os.getpid(), **details)
    with JOURNAL.open("a") as stream:
        stream.write(json.dumps(row) + "\n")


# Journal after the real Redis operation succeeds, in the parent that owns the channel.
_append, _ack, _reject = QoS.append, QoS.ack, QoS.reject
tags = {}


def append(qos, message, delivery_tag):
    result = _append(qos, message, delivery_tag)
    task_id = tags[delivery_tag] = message.headers.get("id")
    record("reserved", task_id, tag=delivery_tag, type=message.content_type)
    return result


def ack(qos, delivery_tag):
    result = _ack(qos, delivery_tag)
    record("ack", tags.get(delivery_tag), tag=delivery_tag)
    return result


def reject(qos, delivery_tag, requeue=False):
    result = _reject(qos, delivery_tag, requeue=requeue)
    record("reject", tags.get(delivery_tag), tag=delivery_tag, requeue=requeue)
    return result


if os.environ.get("U5_TRACE_QOS") != "off":
    QoS.append, QoS.ack, QoS.reject = append, ack, reject


@signals.task_prerun.connect
def attempt(task_id, task, **unused):
    record("attempt", task_id, retries=task.request.retries,
           redelivered=bool(task.request.delivery_info.get("redelivered")), eta=task.request.eta)


@signals.task_postrun.connect
def outcome(task_id, state, retval, **unused):
    record("outcome", task_id, state=state, result=str(retval))


@signals.task_revoked.connect
def revoked(request, expired, **unused):
    record("revoked", request.id, expired=expired)
