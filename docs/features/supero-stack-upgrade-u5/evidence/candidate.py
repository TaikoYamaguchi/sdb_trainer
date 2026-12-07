"""Run the standard G0 fixture with U5's exact Redis image and startup command."""
import json
import sys

from run_product import baseline as b

REDIS = "redis:8.12.1@sha256:0bcd6f821eb9c2f05eb90b2442f3dde12785a76d006f57b1c524a2ced486ff96"


def compose(env, *args, **kwargs):
    # Project only Redis.command. Never start services from the product overlays.
    raw = b.command(b.DOCKER + ["compose","--env-file","/dev/null","-f","docker-compose.yml",
                                "config","--no-interpolate","--format","json","redis"])
    service = json.loads(raw.stdout[raw.stdout.index("{"):])["services"]["redis"]
    assert service["image"] == REDIS
    overlay = b.LOCAL / env["SUPERO_TEST_RUN_ID"] / "u5-redis.json"
    projected = json.dumps({"services":{"redis":{"command":service["command"]}}})
    if overlay.exists():
        assert overlay.read_text() == projected
    else:
        overlay.write_text(projected)
    return b.command(b.DOCKER + ["compose","--env-file","/dev/null","-p",env["SUPERO_TEST_PROJECT"],
                                 "-f",str(b.ROOT/"compose.u0-test.yml"),"-f",str(overlay),*args],
                     env=env,**kwargs)


if __name__ == "__main__":
    b.REDIS_IMAGE = REDIS
    b.compose = compose
    sys.exit(b.main())
