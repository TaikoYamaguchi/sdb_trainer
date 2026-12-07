"""Test-only worker observer installed as sitecustomize in the disposable worker."""
import os
if os.environ.get("SUPERO_TEST_MODE") == "1" and os.environ.get("U5_OVERLAY_FIXTURE") == "1":
    from test_safety import require_test_target
    require_test_target()
    from pathlib import Path
    import time
    import product_fixture
    from celery.signals import task_prerun

    @task_prerun.connect
    def hold_first_pre_effect(task, task_id, **unused):
        if task.name != "app.tasks.deliver_notification":
            return
        arm = Path("/tmp/u5-arm-before-dispatch")
        if arm.exists():
            arm.unlink()
            Path("/tmp/u5-before-dispatch").write_text(task_id)
            # The fixture fences this entire process group while the parent is stalled.
            time.sleep(180)
