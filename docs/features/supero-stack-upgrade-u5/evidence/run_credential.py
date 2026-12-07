"""Run credential qualification on the staged candidate image with only loopback."""
import json
import secrets
import subprocess
import sys

from run_product import baseline as b, HERE


def main(image):
    b.endpoint()
    preflight = json.loads(subprocess.check_output([sys.executable, str(b.ROOT/"scripts/u0_negative.py")]))
    assert preflight["passed"] and all(not any(row["counters"].values()) for row in preflight["results"])
    token = secrets.token_hex(6)
    label = "supero.u5.auth=" + token
    args = b.DOCKER + ["run","--rm","-i","--network","none","--label",label,
                       "--read-only","--tmpfs","/tmp","-e","SUPERO_TEST_MODE=1",
                       "-e","SUPERO_TEST_RUN_ID="+token,
                       "-e",f"DATABASE_URL=postgresql://supero_test:synthetic_only@supero-test-db-{token}:5432/supero_upgrade_test_{token}",
                       image,"python","-"]
    with (HERE/"credential_transport.py").open() as source:
        run = subprocess.run(args, env=b.ENV, stdin=source, capture_output=True, text=True)
    if run.returncode:
        sys.exit(run.stderr)
    assert not b.command(b.DOCKER+["ps","-aq","--filter","label="+label]).stdout.strip()
    print(json.dumps(dict(run=token,image=b.command(b.DOCKER+["image","inspect",image,"--format","{{.Id}}"]).stdout.strip(),
                          network="none",owned_cleanup_verified=True,**json.loads(run.stdout)),indent=2))


if __name__ == "__main__":
    main(sys.argv[1])
