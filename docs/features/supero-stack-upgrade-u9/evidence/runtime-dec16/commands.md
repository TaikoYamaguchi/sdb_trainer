# December 16 runtime validation commands

These are records of an isolated comparison. The [driver archive](drivers.tar.gz) and [hashes](drivers-members.json) include the original failed trial, orchestration, receipt packers and final gate command. The other archives contain their own probes and logs. Paths and IDs identify this run. For a repeat, provision fresh owned resources, bind every revision and digest again and review the new inputs before execution. Never run a raw project Compose file or reuse a namespace by name.

The first workspace was `PJ/scratch/u9-runtime-6ff6b2`. The corrected workspace was `PJ/scratch/u9-runtime-6ff6b2-r2`. The latter references verified control bytes from the first via control-proof.py. The registered worktree was `PJ/sdb_trainer-issue-14`. In the command record, REPO denotes this directory, A its docs/features/supero-stack-upgrade-u9/evidence/runtime-dec16 directory and PJ their common workspace root. CONTROL is 4fa31a824d049307d304b7ce2183d8f7a8145516. Files rev and freeze-rev identify the corrected product and receipt. The failed product used c6eb9534 and freeze 3bf74a5c.

## Isolation, graph and image checks

The allowlist in project.py stages Git sources with offline substitutions. stage.py adds the reviewed U1/U6 fixtures. The initial projection omitted the two test entry scripts. The observed entry failed before execution. The repeat restored both scripts verbatim inside each synthetic checkout. The following commands include subcommands of the archived drivers. Each engine check targets the verified local Colima socket. The negative drivers additionally reject socket and Docker attempts in the parent process.

```sh
df -h .
docker context inspect colima --format '{{.Endpoints.docker.Host}}'
docker --context colima info --format '{{.Name}} {{.Architecture}} {{.OSType}}'
python3 -B stage.py control "$CONTROL"
python3 -B negative-control.py
python3 -B scripts/u6_rehearsal.py negative
python3 -B scripts/u8_rehearsal.py negative
bash slim.sh
bash packages.sh
bash resources.sh
bash closure.sh
python3 -B "$A/check_packages.py" before-inventory.json
python3 -B meta.py
python3 -B recheck.py "$A/metadata.json" > archives.json
python3 -B solve.py
python3 -B clean.py control before
python3 -B freeze-image.py installed-before "$(jq -r .image before/result.json)" "$CONTROL" control
python3 -B inventory.py before
python3 -B scan.py before
bash native.sh before
bash builder.sh
bash rerun.sh
python3 -B control-proof.py
python3 -B metrics.py
python3 -B receipt.py
python3 -B current.py "$(cat freeze-rev)"
python3 -B refusal.py
python3 -B inverse.py
```

The mixed-architecture libc-bin simulation failed. packages.sh and closure.sh verified separate binary downloads. The initial meta.py lookup needed name normalization. The fresh recheck selected exact releases. solve.py recorded the compatible graph and the failed strict solve. builder.sh ran an explicit builder target, inventory.py builder and scan.py builder. The corrected image reused that unchanged builder comparison. rerun.sh staged the corrected revision, ran negative-after.py, clean.py candidate after, freeze-image.py, inventory.py after, scan.py after, bind-fresh.py and native.sh after. current.py ran the repository's u9_freeze.py on its declared inputs in a synthetic directory. It preserved the older dated evidence. See [graph members](graph-members.json).

## API and clients

The [regression archive](regression.tar.gz) and [replay](replay.tar.gz) contain the scripts, command records and receipts. Both clean images ran the first three commands in each PG12 and PG19 runner after G0. suites.sh repeated both negative commands before each entry, suite and data action. regress.sh ran the candidate suites and transition driver, then identify.py.

```sh
python -m pip check
python -m pytest --collect-only -q
python -m pytest -vv --tb=short
bash suites.sh control
bash regress.sh
bash scripts/test.sh -vv --tb=short
python3 -B scripts/u6_rehearsal.py suite
python3 -B scripts/u6_rehearsal.py data
python3 -B transition.py "$PWD/candidate" "$PWD" "$(cat rev)"
python3 -B identify.py
python3 -B elf_check.py
bash sms.sh before after
bash transport.sh before after
python3 -B verify.py
python3 -B client.py "$PWD/wire-fresh" "$PJ/scratch/u9-registry-refresh-R0JmcqbI/new-sdk/flutter/bin/cache/dart-sdk/bin/dart"
python3 -B transition-fresh.py "$PWD/candidate" "$PWD" "$(cat rev)"
python3 -B replay-check.py
```

## Worker and stack

The two runtime.sh invocations used separate namespaces and image bindings. The first returned 1 because the supervised U5 fixture could not execute kill. Its separate dev, prod and joined results are historical. runtime.sh ran the worker drivers below and the live observer worker_ids.py. A collection attempt before the corrected prod result existed stopped at the missing file. Only a complete pair can be packed. The original joined.py created the private profile. vm.sh waited for its verified teardown and shutdown, prepared the new paths and bindings and called the corrected joined.py, pinned.py, solo.py and vm_receipts.py in sequence. Both joined drivers used U6/U8 negative checks and a private socket. The ordinary run called scripts/u9_stack.py. The pinned run kept the exercises and used the measured archive with additional process and journal observations.

```sh
bash runtime.sh
python3 -B worker.py "$PWD/candidate" "$(cat rev)"
python3 -B worker-extra.py
python3 -B overlay.py dev
python3 -B overlay.py prod
python3 -B reconcile.py
python3 -B collect_workers.py
python3 -B joined.py "$(cat rev)"
bash vm.sh
python3 -B pinned.py
python3 -B solo.py
python3 -B vm_receipts.py
python3 -B bundle.py graph regression
python3 -B collect_drivers.py
```

## Repository gate and exclusions

From the issue worktree, gate.sh ran the two negatives above followed by these commands. Qualification must continue to fail while the recorded gates are unresolved.

```sh
python3 -B scripts/tests/test_u9_freeze.py -v
python3 -B scripts/tests/test_u9_gate.py
python3 -B scripts/u9_gate.py
```

No npm package script applies. The scripts package lock has no accompanying package.json. No Flutter source, lock or platform project changed. The full mobile replay, default analyzer, native builds and device cohorts were outside this comparison. The prior 61 original cases and 194 infos remain on record. No AMD64 runtime, real OAuth/FCM or SMS, signed build, representative staging, production-scale recovery, operational cutover, real auxiliary inputs, deployment, store submission or merge was attempted. The local HTTP receivers and synthetic secrets provide no provider, device or identity assurance.
