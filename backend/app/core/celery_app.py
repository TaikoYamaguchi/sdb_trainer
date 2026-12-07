from celery import Celery

celery_app = Celery("worker", broker="redis://redis:6379/0")
celery_app.conf.update(
    task_routes={"app.tasks.*": "main-queue"},
    task_serializer="json",
    accept_content=["json"],
    broker_transport_options={"visibility_timeout": 90, "socket_connect_timeout": 2,
                              "socket_timeout": 3},
    worker_cancel_long_running_tasks_on_connection_loss=True,
    worker_prefetch_multiplier=1,
)
