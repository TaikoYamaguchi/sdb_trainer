# Uvicorn comparison commands

The operator selected mono-spec supero-stack-upgrade-u9 in PJ/sdb_trainer-issue-14. The driver directory W was PJ/scratch/u9-uvicorn-5d2ab5. Use new owned destinations and rebind hashes before repeating. Do not reuse project IDs or redirect a Docker client to another socket. None of the commands require an actual account or provider. There is no tracked package.json. scripts/package-lock.json has an empty packages object.

## Baseline and candidate

The [graph archive](graph.tar.gz) includes the drivers, exact revisions, solver observations, offline database metadata, scanner receipts, public freeze and gate outputs. Its [manifest](graph-members.json) uses SHA-256. Project only Git inputs from project.py and stage.py with the hash-verified synthetic security stub. No checkout of a private environment file. The two shell entry scripts come from each projection's HEAD. Restore here is limited to those files in the disposable projection.

```sh
df -h .
colima list
docker context inspect colima --format '{{.Endpoints.docker.Host}}'
docker --context colima info --format '{{.Name}} {{.Architecture}} {{.OSType}}'
colima ssh -- df -h /var/lib/docker
cd "$W"
export TMPDIR="$W/tmp"
python3 -B stage.py control "$(cat base)"
python3 -B negative-control.py
(cd control && python3 -B scripts/u6_rehearsal.py negative && python3 -B scripts/u8_rehearsal.py negative && git restore --source=HEAD --worktree --staged -- scripts/test.sh scripts/test_backend.sh)
bash baseline.sh
python3 -B registry.py
bash suites.sh control
python3 -B service.py before
python3 -B adapt.py
bash rerun.sh
python3 -B solve.py
python3 -B service.py after
python3 -B metrics.py
python3 -B receipt.py
python3 -B match.py
```

The first control service probe recorded parent and child lifecycles through Uvicorn logs. The second control and candidate added explicit parent and timestamp fields for the Step 5 finding. See [both versions](service.tar.gz) and [member digests](service-members.json). The scratch adaptation ran once on copies of the previous builder scripts before further driver edits. Use the final archived scripts directly for inspection. No protocol implementation or service argument changed.

The no-cache arms ran both negative commands and the positive probe before discovery, python -m pip check, python -m pytest --collect-only -q and python -m pytest -vv --tb=short. Each suites.sh invocation ran both negative commands before each of bash scripts/test.sh -vv --tb=short and python3 -B scripts/u6_rehearsal.py suite and data. The clean and rebuilt images have separate identities. Both fresh installs used the actual Dockerfile with hashes enforced. The additional dry runs used the preceding slim builder, public PyPI, --ignore-installed and no caches. The strict direct set differs from the candidate only at HTTPX.

## Freeze and backout

From the issue worktree, bash "$W/gate.sh" at the freeze commit ran the following commands. The qualification exit was 1. The inverse used a separate Git index and a projected subset of the restored tree.

```sh
python3 -B scripts/u6_rehearsal.py negative
python3 -B scripts/u8_rehearsal.py negative
python3 -B scripts/tests/test_u9_freeze.py -v
python3 -B scripts/tests/test_u9_gate.py
python3 -B scripts/u9_gate.py
git diff --binary "$(cat "$W/parent")" "$(cat "$W/freeze-rev")" > "$W/inverse.patch"
cd "$W"
python3 -B current.py "$(cat freeze-rev)"
python3 -B refusal.py
python3 -B inverse.py
```

The inverse verified git apply --cached --reverse --check, the reverse itself, the full git write-tree result and original file digests, then ran all six predecessor freeze tests. The public audit used the committed freeze inputs in scratch. The dated predecessor receipts remain intact.

## Service regressions

The compiled client used the frozen Dart SDK under PJ/scratch/u9-registry-refresh-R0JmcqbI/new-sdk. The previous current executable came from the builder comparison. The other two cohorts used the recorded CBC and GCM binaries. Each binary and lock was checked before use. The exercise wrapper started runtime.sh and regress.sh, then the following subcommands, some concurrently.

```sh
python3 -B client.py "$PWD/wire-fresh" "$PWD/../u9-registry-refresh-R0JmcqbI/new-sdk/flutter/bin/cache/dart-sdk/bin/dart"
bash exercises.sh
bash sms.sh before after
bash transport.sh before after
python3 -B transition.py "$PWD/candidate" "$PWD" "$(cat rev)"
bash suites.sh candidate
python3 -B identify.py
python3 -B elf_check.py
python3 -B verify.py
python3 -B transition-fresh.py "$PWD/candidate" "$PWD" "$(cat rev)"
python3 -B replay-check.py
python3 -B rebuilds.py
python3 -B worker_ids.py
python3 -B worker.py "$PWD/candidate" "$(cat rev)"
python3 -B worker-extra.py
python3 -B overlay.py dev
python3 -B overlay.py prod
python3 -B reconcile.py
```

## Private stack and measurement

The first stack run used the unchanged scripts/u9_stack.py with the current U8 Nginx harness. The second used the nginx-dec16 archive driver rebound to this source, tar, scanner report, layers and inventory. The separate startup race control from the earlier harness change was outside this dependency comparison. The VM driver starts the pinned replay only after the ordinary run and shutdown have returned success. It then requires completed worker and client receipts before the load run. The preparation and receipt checks are in [drivers.tar.gz](drivers.tar.gz). All three starts used the dedicated U8 profile with its own CLI configuration, Unix socket, private directories and no SSH agent.

```sh
python3 -B joined.py "$(cat rev)"
python3 -B prepare_vm.py
bash vm.sh
python3 -B pinned.py
python3 -B solo.py
python3 -B vm_receipts.py
python3 -B worker_totals.py
python3 -B collect_workers.py
python3 -B journeys.py
python3 -B bundle.py graph service
python3 -B bundle.py regression
python3 -B drivers.py
```

The three Python invocations immediately below bash vm.sh are its subcommands. Do not repeat them on the same projects. The archived absolute names identify this job. The compressed files contain selected receipts and drivers. Original image tars, binaries and full scratch checkouts remain local.

## Scope and publication

Check changes with git diff --check, git merge-base --is-ancestor against master 4d8c1d06 and SHA-256 on the product manifest. For the published head check the GitHub branch ref, comparison, decoded blobs, Actions run, job steps and log against the commit. Record the final job URL, command outcome and review on issue 14.

Skipped mobile suites and analyzer, simulator and device access, signing, app distribution, AMD64 execution, real accounts, OAuth, FCM/APNs or SMS delivery, operational access, original CSV and notebooks, representative staging and production exercises. No CI or service setting change, no deployment, waiver, PR or merge.
