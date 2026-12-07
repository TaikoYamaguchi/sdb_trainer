"""Pause each of five test-owned example tasks. Product code and real QoS are intact."""
import os
if os.environ.get("U5_INDEPENDENT_BUSY") == "1":
    from test_safety import require_test_target
    require_test_target()
    import json
    import time
    from celery.signals import task_prerun, task_postrun

    @task_prerun.connect
    def pause(task, task_id, args, **unused):
        if task.name == "app.tasks.example_task" and args == ["independent busy control"]:
            time.sleep(16)

    @task_postrun.connect
    def record(task, task_id, retval, **unused):
        row = dict(id=task_id, name=task.name, boot=os.environ.get("SUPERO_WORKER_BOOT"),
                   result=retval, at=time.monotonic())
        with open("/tmp/u5-backlog-trace", "a") as logfile:
            print(json.dumps(row), file=logfile)
