"""Container init process, periodic outbox publisher and Celery group supervisor."""
import logging
import os
import signal
import subprocess
import sys
import time
from pathlib import Path
from uuid import uuid4

from redis import Redis, RedisError

from app.core.celery_app import celery_app

LOG = logging.getLogger(__name__)


def fence(child):
    # The container runtime fences remaining descendants when PID 1 exits.
    for sig, grace in ((signal.SIGTERM, 5), (signal.SIGKILL, 5)):
        try:
            os.killpg(child.pid, sig)
        except ProcessLookupError:
            return
        until = time.monotonic() + grace
        while time.monotonic() < until:
            child.poll()  # reap the group leader
            try:
                os.killpg(child.pid, 0)
            except ProcessLookupError:
                return
            time.sleep(.1)
    LOG.error("Worker group still visible after SIGKILL; container fencing required")


def scanner():
    from app.db.notification_delivery import publish_due

    def publish(intent_id):
        celery_app.send_task("app.tasks.deliver_notification", args=[1, intent_id], retry=False)
    broker = Redis(host="redis", socket_connect_timeout=2, socket_timeout=2)
    while True:
        try:
            if broker.llen("main-queue") < 16:
                publish_due(publish)
        except Exception as exc:
            LOG.warning("Notification scan deferred (%s)", type(exc).__name__)
        time.sleep(2)


READY = Path("/tmp/supero-worker-ready")


def publish_readiness():
    pending = READY.with_suffix(".tmp")
    pending.write_text(f"{pid1_start()} {time.monotonic()}")
    pending.replace(READY)


def healthy():
    try:
        # PID 1 start time changes on a Docker restart, even on the same writable layer.
        identity, seen = READY.read_text().split()
        return identity == pid1_start() and 0 <= time.monotonic() - float(seen) < 55
    except (OSError, ValueError, IndexError):
        return False


def pid1_start():
    return Path("/proc/1/stat").read_text().rsplit(")", 1)[1].split()[19]


def supervise():
    READY.unlink(missing_ok=True)
    boot = uuid4().hex
    env = dict(os.environ, SUPERO_WORKER_BOOT=boot)
    command = [sys.executable, "-m", "celery", "-A", "app.tasks", "worker",
               "-Q", "main-queue", "-c", "1", "-P", "prefork", "-l", "INFO",
               "--hostname", f"worker-{boot}@%h"]
    worker = subprocess.Popen(command, env=env, start_new_session=True)
    relay = None
    try:
        relay = subprocess.Popen([sys.executable, "-m", "app.worker", "scan"],
                                 env=env, start_new_session=True)
        with Redis(host="redis", socket_timeout=2, socket_connect_timeout=2) as broker:
            nonce = None
            progress = Path(f"/tmp/supero-consumed-{boot}")
            last_consumed = None
            while worker.poll() is None and relay.poll() is None:
                try:
                    broker.ping()
                    # The FIFO can be doing real work for longer than a probe's TTL.
                    # Only this supervised boot can publish its consumption marker.
                    if progress.exists():
                        consumed = progress.stat().st_mtime_ns
                        if consumed != last_consumed and 0 <= time.time() - consumed / 1e9 < 25:
                            publish_readiness()
                            last_consumed = consumed
                    if nonce is None:
                        nonce = uuid4().hex
                        deadline = time.monotonic() + 55  # 25 s hard-limit grace + 30 s
                        celery_app.send_task("app.tasks.worker_probe", args=[boot, nonce],
                                             expires=55, retry=False)
                    if broker.get(f"supero:worker:{boot}:{nonce}") == b"ready":
                        publish_readiness()
                        LOG.info("Consumer ready, boot=%s probe=%s", boot, nonce)
                        nonce = None
                        time.sleep(2)
                    elif time.monotonic() >= deadline:
                        # A healthy worker may still be draining older FIFO deliveries.
                        if progress.exists() and time.time() - progress.stat().st_mtime < 25:
                            nonce = None
                            continue
                        LOG.error("Consumer missed probe, boot=%s", boot)
                        break
                except RedisError:
                    READY.unlink(missing_ok=True)
                    nonce = None
                time.sleep(.5)
    finally:
        READY.unlink(missing_ok=True)
        if relay:
            fence(relay)
        fence(worker)
    return 1


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO)
    if sys.argv[1:] == ["health"]:
        sys.exit(0 if healthy() else 1)
    if sys.argv[1:] == ["scan"]:
        scanner()
    else:
        def stop(*unused):
            raise SystemExit(0)
        signal.signal(signal.SIGTERM, stop)
        signal.signal(signal.SIGINT, stop)
        sys.exit(supervise())
