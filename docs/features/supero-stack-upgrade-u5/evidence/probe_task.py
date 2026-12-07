"""Non-idempotent, synthetic provider for the U5 failure-window experiment."""
from time import sleep

from redis import Redis

from app.core.celery_app import celery_app

broker = Redis(host="redis", decode_responses=True)
celery_app.conf.broker_transport_options = {"visibility_timeout": 2}
celery_app.conf.worker_prefetch_multiplier = 1


@celery_app.task(name="app.tasks.u5_probe", bind=True, acks_late=True)
def dispatch(self, event, policy):
    if broker.set(f"attempt:{event}", "uncertain", nx=True):
        # Only the stand-in for the provider can observe this fault injection.
        if broker.get(f"provider:accept:{event}") == "yes":
            broker.incr(f"provider:effects:{event}")
        broker.set(f"observer:barrier:{event}", self.request.id)
        while True:
            sleep(1)  # Supervisor kills this worker before the send returns.
    if policy == "retry":
        broker.incr(f"provider:effects:{event}")
    broker.set(f"observer:redelivery:{event}", str(self.request.delivery_info["redelivered"]))
