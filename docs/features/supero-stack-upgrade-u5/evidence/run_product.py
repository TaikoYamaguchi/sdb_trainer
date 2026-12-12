"""Execute a U5 evidence scenario in the existing, label-checked disposable runner."""
import argparse
import hashlib
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
sys.path.insert(0, str(ROOT / "scripts"))
import u0_baseline as baseline


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("token")
    parser.add_argument("scenario", choices=("matrix", "boundaries", "example", "edges", "envelopes", "drain"))
    args = parser.parse_args()
    baseline.endpoint()
    _, containers, _, _ = baseline.identities(args.token)
    manifest = json.loads((baseline.LOCAL / args.token / "manifest.json").read_text())
    assert manifest["token"] == args.token
    assert manifest["env"]["U0_REDIS_IMAGE"] == "redis:8.12.2@sha256:e490f9a6ba3361161b216cfd6f2fc4126c6e41d63b4c3611fb36dd3f14757030"
    checks = json.loads((baseline.LOCAL / args.token / "results.json").read_text())
    assert checks["g0-positive"] == checks["g0-import-probe"] == checks["baseline"] == 0
    baseline.resource_check(args.token, require_runner=True)
    names = ["broker_trace.py", "product_fixture.py", "product_matrix.py"]
    script = {"matrix": "product_matrix.py", "example": "http_probe.py",
              "boundaries": "product_boundaries.py", "edges":"product_edges.py",
              "envelopes":"product_envelopes.py", "drain":"product_drain.py"}[args.scenario]
    if args.scenario == "edges":
        names.append("product_boundaries.py")
    if script not in names:
        names.append(script)
    runner = containers[-1]
    hashes = {}
    for name in names:
        source = HERE / name
        baseline.command(baseline.DOCKER + ["cp", str(source), runner + ":/app/" + name])
        hashes[name] = hashlib.sha256(source.read_bytes()).hexdigest()
    report = baseline.command(baseline.DOCKER + ["exec", runner, "python", script], check=False)
    if report.returncode:
        print(report.stdout[-5000:], file=sys.stderr)
        return report.returncode
    baseline.resource_check(args.token, require_runner=True)
    print(json.dumps(dict(candidate=manifest["source_revision"], project=manifest["project"],
                          source_hashes=hashes, result=json.loads(
                              report.stdout.splitlines()[-1] if args.scenario == "example" else
                              report.stdout.split("U5_RECEIPT\n")[-1])), indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
