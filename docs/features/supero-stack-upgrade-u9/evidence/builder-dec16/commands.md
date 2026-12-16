# Builder validation record

The commands below summarize the actual invocations and their archived subcommands. Paths are relative to PJ/scratch/u9-builder-0251b0 unless specified. REPO denotes PJ/sdb_trainer-issue-14, E its docs/features/supero-stack-upgrade-u9/evidence/runtime-dec16 directory. base, rev and freeze-rev contain the control, product and inventory revisions in the graph archive. The recorded drivers bind absolute locations, unique resources and previous artifacts. Generate new owned locations and verify every hash and teardown before repeating. Running arbitrary Compose inputs is outside this procedure.

## Control and packages

The starting head was a clean descendant of master 4d8c1d06. The existing mono-spec task resumed via the CLI implementation_plan_patch recovery path. Step 5 used the independent report. Tests used the existing synthetic project.py and stage.py with both test entry scripts restored from each exact revision. The control observer and both CLI negative checks preceded application and database work. No service was contacted through an ambient Docker context.

```sh
df -h .
docker context inspect colima --format '{{.Endpoints.docker.Host}}'
docker --context colima info --format '{{.Name}} {{.Architecture}} {{.OSType}}'
colima ssh -- df -h /var/lib/docker
python3 -B stage.py control "$(cat base)"
python3 -B negative-control.py
(cd control && python3 -B scripts/u6_rehearsal.py negative && python3 -B scripts/u8_rehearsal.py negative)
git -C control restore --source=HEAD --worktree --staged -- scripts/test.sh scripts/test_backend.sh
bash baseline.sh
bash suites.sh control
bash vendor3.sh full
bash vendor.sh slim
python3 -B trial.py
python3 -B solve.py
python3 -B recheck.py "$E/metadata.json" > archives.json
bash compare.sh original full
```

trial.sh, broken.sh and vendor3.sh record the initial failures in slim.log, full.log, slim2.log, full2.log and slim3.log. The successful full3.log used vendor3.sh full. The corrected vendor.sh adds the AMD64 selection for slim only. Recheck each regenerated pin list with cmp against the committed list before use. The strict solve must be inspected separately from the driver's exit. Its resolution failure is retained.

## Candidate and rollback

```sh
bash rerun.sh
python3 -B prefix.py
python3 -B sections.py
python3 -B metrics.py
python3 -B receipt.py
python3 -B inverse.py
python3 -B current.py "$(cat freeze-rev)"
python3 -B refusal.py
```

baseline.sh and rerun.sh called clean.py control before and clean.py candidate after. rerun.sh first staged the product and ran negative-after.py. Both clean runs used the U6 builder with --no-cache, then on each owned PG12 and PG19 cluster ran python u0_probe.py, python -m pip check, python -m pytest --collect-only -q and python -m pytest -vv --tb=short. Each arm ran freeze-image.py, inventory.py, scan.py and native.sh. compare.sh builder exported the corresponding target. Each scan used the offline database, High/Critical severity selection and both update skips recorded in scan.py. bind-fresh.py verified all five archives against local layers. The inverse ran git apply --reverse --check before applying in a disposable projection. No working branch rollback was performed.

## Service regressions

```sh
python3 -B client.py "$PWD/wire-fresh" "$PWD/../u9-registry-refresh-R0JmcqbI/new-sdk/flutter/bin/cache/dart-sdk/bin/dart"
bash exercises.sh
python3 -B rebuilds.py
python3 -B bundle.py graph
python3 -B bundle.py regression
```

exercises.sh launched bash runtime.sh and bash regress.sh. The latter ran transition.py against the prior client, suites.sh candidate and identify.py. The earlier wire-fresh client from u9-runtime-6ff6b2-r2 was copied into wire-client. Each suites.sh run repeated both negative guards before bash scripts/test.sh -vv --tb=short and python3 -B scripts/u6_rehearsal.py suite and data. The following were the corresponding driver calls in scratch.

```sh
python3 -B transition.py "$PWD/candidate" "$PWD" "$(cat rev)"
bash sms.sh before after
bash transport.sh before after
python3 -B elf_check.py
python3 -B verify.py
python3 -B transition-fresh.py "$PWD/candidate" "$PWD" "$(cat rev)"
python3 -B replay-check.py
python3 -B worker_ids.py
python3 -B worker.py "$PWD/candidate" "$(cat rev)"
python3 -B worker-extra.py
python3 -B overlay.py dev
python3 -B overlay.py prod
python3 -B reconcile.py
python3 -B worker_totals.py
python3 -B collect_workers.py
python3 -B pack_drivers.py
```

## Private engine

The first preflight selected the wrong Colima profile for df and stopped before stack startup. The next used --profile u8 and found over 58 GiB free. The legacy Nginx check did not observe the required 404. No candidate service had started. The driver did not record the returned code. Keep the failure unexplained. A fresh projection and project repeated the same check without changing its oracle. The prior profile was reused only after observed teardown and shutdown and a new empty-engine check.

```sh
python3 -B joined.py "$(cat rev)"
python3 -B prep_vm.py
bash vm.sh
python3 -B pinned.py
python3 -B solo.py
python3 -B vm_receipts.py
```

joined.py ran python3 -B scripts/u9_stack.py on the private profile. prep_vm.py bound archive and context hashes before the rerun. The final vm.sh calls the last three Python programs above. solo.py runs solo-run.py only on the empty engine after both inventories match. The fixed test project names in the receipts belong to this execution.

## Repository gate and exclusions

From the issue worktree, bash "$LAB/gate.sh" runs the following commands with LAB set to the scratch directory.

```sh
python3 -B scripts/u6_rehearsal.py negative
python3 -B scripts/u8_rehearsal.py negative
python3 -B scripts/tests/test_u9_freeze.py -v
python3 -B scripts/tests/test_u9_gate.py
python3 -B scripts/u9_gate.py
```

No tracked package.json or applicable npm suite. No application, mobile, Redis server or database version change. No fresh Flutter analyzer or full mobile test run, native builds, AMD64 execution, physical devices, signed archives, live identity or provider calls, external delivery, operational DB, real CSV, notebooks, representative staging, production rollback or deployment. The prior 61 original Flutter tests and 194 analyzer infos remain historical. No field qualification is inferred.
