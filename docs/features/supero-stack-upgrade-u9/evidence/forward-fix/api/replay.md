# Reproduce the predecessor API check

The three Linux ARM64 binaries compile the two historical workout repositories and models and the repaired implementation from their exact Git blobs. Each uses its locked HTTP packages. The harness supplies the synthetic account, loopback origin and compile-time UI types. Creating, fetching, editing and decoding the workout use the product code and an actual FastAPI process backed by PG12. Dart 3.14.2 compiles all three projections. The CBC Android fixture separately uses its historical Flutter 3.22.3 SDK.

Run from the registered issue-14 worktree with the adjacent issue-5 worktree, its sealed ca78730adefe context, Ruby, Python, Docker, Colima and the pinned Flutter SDK. The preflight checks the sanitized context against its committed 80-member manifest. The resulting image must contain all 79 packaged files and exactly the same 99-distribution Python freeze as the historical image. Prepare a new private volume and project for each run.

```sh
set -eu
pj=$(dirname "$PWD")
work=$(mktemp -d "$pj/scratch/u9-api-replay.XXXXXXXX")
vm="$pj/.u8-$(openssl rand -hex 6)"
mkdir -m 700 "$vm"
mkdir -m 700 "$vm/c" "$vm/l" "$vm/cli" "$vm/cache" "$vm/share"
api=docs/features/supero-stack-upgrade-u9/evidence/forward-fix/api
dart="$pj/sdb_trainer-issue-5/.u0-runtime/flutter-3.50.2/bin/cache/dart-sdk/bin/dart"
python3 -B ../sdb_trainer-issue-5/scripts/u0_negative.py > "$work/old-negative.json"
python3 -B scripts/u6_rehearsal.py negative
python3 -B scripts/u8_rehearsal.py negative
python3 -B "$api/prepare_clients.py" "$work/clients" "$dart"
private_vm() {
  env -u SSH_AUTH_SOCK -u DOCKER_HOST -u DOCKER_CONTEXT \
    COLIMA_HOME="$vm/c" LIMA_HOME="$vm/l" DOCKER_CONFIG="$vm/cli" \
    XDG_CACHE_HOME="$vm/cache" colima "$@"
}
(cd "$vm/share" && private_vm start u8 --activate=false --ssh-agent=false \
  --ssh-config=false --port-forwarder=none --cpus 4 --memory 5 --disk 35 --mount "$vm/share:w")
python3 -B "$api/rehearse.py" "$vm" "$work/clients" "$work/receipt.json"
```

The driver checks the private endpoint and engine, inspects ownership and port bindings, then runs the positive G0 probe before starting Uvicorn. Each client invocation starts a new process in the API's network namespace. The SQL observer uses the verified database and an independent PostgreSQL client. A passing receipt requires exit 0, `status=passed`, five client observations per historic client, seven SQL cutoffs and verified cleanup. The last cutoff must retain both accounts and their edited nested weights. If a run fails, inspect its private evidence and confirm resource ownership before cleanup. After checking this run's receipt and confirming its dedicated VM has no remaining rehearsal resources, stop and delete that VM from the same shell.

```sh
(cd "$vm/share" && private_vm stop u8 && private_vm delete u8 --force --data)
```

The exact revisions, both runtime image IDs, package and executable hashes, unique project/volume/DB names, returned row IDs and SQL payloads are recorded in the [receipt](receipt.json).
