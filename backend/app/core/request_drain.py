"""Coordinate HTTP transaction admission with this Compose project's DB service."""
import asyncio
from contextlib import asynccontextmanager
import os
from pathlib import Path
import stat
import time

DIRECTORY = Path("/run/supero-http-drain")


@asynccontextmanager
async def http_admission():
    project = os.environ.get("SUPERO_HTTP_DRAIN_PROJECT")
    if project is None:
        yield True
        return

    import fcntl

    deadline = time.monotonic() + 50
    while project and time.monotonic() < deadline:
        descriptor = None
        admitted = False
        try:
            try:
                descriptor = os.open(DIRECTORY / "project.lock", os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK)
                if stat.S_ISREG(os.fstat(descriptor).st_mode):
                    fcntl.flock(descriptor, fcntl.LOCK_SH | fcntl.LOCK_NB)
                    admitted = (
                        os.read(descriptor, 256) == (project + "\n").encode()
                        and stat.S_ISREG((DIRECTORY / "accepting").lstat().st_mode)
                    )
            except OSError:
                pass
            if admitted:
                yield True
                return
        finally:
            if descriptor is not None:
                os.close(descriptor)
        await asyncio.sleep(0.1)
    yield False
