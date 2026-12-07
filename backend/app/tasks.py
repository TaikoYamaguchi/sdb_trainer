import os

from app.core.celery_app import celery_app


@celery_app.task(acks_late=True)
def example_task(word: str) -> str:
    return f"test task returns {word}"


@celery_app.task(acks_late=True, reject_on_worker_lost=True, time_limit=25)
def deliver_notification(version, intent_id):
    from app.db.notification_delivery import dispatch

    if version != 1 or type(intent_id) is not int or intent_id < 1:
        raise ValueError("Invalid notification envelope")
    return dispatch(intent_id)


@celery_app.task(acks_late=True, time_limit=5)
def worker_probe(boot_id, nonce):
    if boot_id == os.environ.get("SUPERO_WORKER_BOOT"):
        from redis import Redis
        with Redis(host="redis", socket_timeout=2) as broker:
            broker.setex(f"supero:worker:{boot_id}:{nonce}", 40, "ready")
