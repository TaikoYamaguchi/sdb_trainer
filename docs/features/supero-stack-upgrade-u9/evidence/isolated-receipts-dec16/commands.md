# Observation commands and rollback

Run the offline comparison from the registered issue worktree. The execution source for the observations was `e84c61d39f7e69b85f0c7b32e972fe80163bb952`. The archived drivers expect that exact checkout, a fresh directory immediately under PJ/scratch and the listed local prerequisites. They refuse a different revision. The results and comparator are separate U9 documentation.

## Control and local checks

Ran `git fetch origin master agent/issue-14-supero-u9`, `git status --short --branch`, `git worktree list`, `git merge-base --is-ancestor 4d8c1d06775e44975a36cb0940be507ddfe38e85 HEAD`, `git check-ignore .playspec/`, `playspec status` and `playspec prompt --no-copy`. The desync since e9306fe4 matches the published Maven and matrix changes across 33 paths. No rollback of workflow state. The merged total and phase digests match the later U6 handoff in the U9 spec. No package.json, and scripts/package-lock.json has no packages.

The private scratch location was PJ/scratch/u9-receipts-855638. The commands below use a fresh equivalent. Run G0 first, with Python assertions enabled. The actual capture compared the four G0 outputs byte for byte. All 58 U0 controls and 18 U6/U8 checks matched. The parent observer saw zero socket connects and zero Docker processes. The child sentinels had zero effects. The disabled Firebase control is a positive no-effect case.

```sh
set -eo pipefail
D=docs/features/supero-stack-upgrade-u9
E=$D/evidence
M=$E/matrix-dec16
N=$E/isolated-receipts-dec16
S=$(mktemp -d "$PWD/../scratch/u9-observations.XXXXXX")
export TMPDIR="$S"
python3 -B scripts/u6_rehearsal.py negative > "$S/u6.txt"
python3 -B scripts/u8_rehearsal.py negative > "$S/u8.txt"
python3 -B scripts/u0_negative.py > "$S/u0.json"
python3 -B "$M/refusals.py" > "$S/refusals.json"
for file in u6.txt u8.txt u0.json refusals.json; do cmp "$M/$file" "$S/$file"; done
python3 -B scripts/tests/test_u9_gate.py -v
python3 -B scripts/tests/test_u9_freeze.py -v
python3 -B scripts/u9_gate.py --fingerprint
python3 -B scripts/u9_gate.py > "$S/gate.txt" || test "$?" = 1
cmp "$M/gate.txt" "$S/gate.txt"
python3 -B "$M/compare.py" | cmp "$M/comparison.json" -
python3 -B "$N/reconcile.py" | cmp "$N/crosswalk.json" -
```

[11 checker cases](checker.txt) and [six freeze cases](freeze.txt) passed, including stale, skipped, unsupported, changed and missing inputs. The fingerprint is `d2f9d9ea947231d82228c839180148b4a56cc651d0b979ff4616bdfc4eedfa7f`. Qualification returned 1 with the same 18 lines. The offline comparator verifies all 19 joined and 205 worker archive members, including the original overlay and journal drivers. It reads the earlier comparison's question marks and the original typed expectations. Its output is descriptive. Require byte comparison as shown.

## Isolated measurements

Before switching to the exact observation source in a disposable workspace, copy observe.py, comments.py and mobile.py from this directory into S. For this capture we used the reviewed scratch originals. We copied project.py and stage.py from PJ/scratch/u9-uvicorn-5d2ab5 after comparing them with [graph-members.json](../uvicorn-dec16/graph-members.json). Their SHA-256 values are `2a76be0ef7d14f91b5876a7befd61e346885c27cc94d52ac160360d300fca6f5` and `3901a2dc65a6480fe9acd46d6f027b364ec031615f4c46dd9d85ce15541fe2c6`. Use the original registered path at the observation revision. Never reset a published branch to replay them.

```sh
python3 -B "$S/stage.py" server e84c61d39f7e69b85f0c7b32e972fe80163bb952
python3 -B "$S/observe.py" comments
python3 -B "$S/observe.py" dev
python3 -B "$S/observe.py" prod
python3 -B "$S/observe.py" mobile
```

All four exits were zero. Mobile overlapped the prod fixture. Each invocation checked G0, the explicit colima Unix socket, linux/aarch64 engine, CPUs, free host disk, VM disk and available VM memory before execution. See the per-run JSON and [mobile preflight](mobile-preflight.json). Commands included `docker context inspect colima --format '{{.Endpoints.docker.Host}}'`, `docker --context colima info --format '{{.Name}} {{.OSType}} {{.Architecture}} {{.NCPU}} {{.MemTotal}}'`, `colima ssh -- df -Pk /var/lib/docker` and `colima ssh -- grep '^MemAvailable:' /proc/meminfo`. Capacity checks reserve 10 GiB host, 5 GiB VM and 2 GiB available memory for these bounded no-build runs. These checks do not admit a fresh nine-service VM.

- [Server driver](observe.py) rechecked both negatives inside the allowlisted projection and matched the staged context. It uses the existing local index and pinned images and the previously checksum-verified Compose 5.8.1 plugin. Each overlay rechecks the plugin hash, starts a generated U7 fixture, inspects all six services and verifies ownership before cleanup. No overlay restart or full joined journey repeated.
- PG19 ran `python u0_probe.py`, `python -m pytest -vv --tb=short app/api/api_v1/routers/tests/test_comments.py` and `python -` with [comments.py](comments.py) on stdin inside fresh disposable runners. The runner saved SHA-256 of stdout and stderr and only structured observations. Full raw backend streams were not retained. The comment receipt includes four full-body digests.
- [Mobile driver](mobile.py) verified the earlier SDK, sandbox, runner, fixture and projector, cloned the offline Pub cache and invoked U3 prepare_ios.py with the exact revision. The loopback-only runner executed `flutter --version --machine`, `flutter pub get --offline --enforce-lockfile`, then `flutter test --no-pub --machine test/append_lost_reply_test.dart` twice, control first. Setup rewrote analysis options. The driver restored the tracked bytes before either test and checked all inputs before and after each. It restored the added scratch fixture after observing it. The JSONL streams substitute <projection>/ for the absolute work root and remove blank lines. Raw stream hashes are in mobile.json.

No image builds or pulls, full regression suites, analyzer, native builds, live providers, simulator or physical device access, operational or auxiliary data, new staging, unmodified hosted retries or release operations. No edits to product, tests, workflows, qualification pair, earlier comparison or gate. The prior runs and all failure evidence remain available.

## Inverse and triggers

Ran the following against the final evidence revision with a private index. Restoring the parent tree removes only the evidence and navigation link. For any later correction retain the published bytes and use a reviewed follow-up. Never attempt shared cleanup. The fresh server fixtures already verified teardown and used unique names.

```sh
base=e84c61d39f7e69b85f0c7b32e972fe80163bb952
git diff --check "$base" HEAD
git diff --name-only "$base" HEAD
git diff --binary "$base" HEAD > "$S/inverse.patch"
(
  export GIT_INDEX_FILE="$S/private-index"
  git read-tree HEAD
  git apply --cached --reverse --check "$S/inverse.patch"
  git apply --cached --reverse "$S/inverse.patch"
  test "$(git write-tree)" = 1fb464ae64674313be537af7d3eb053490b962cf
)
```

Inspected all eight workflows including workflow_call. Only supero-u9.yml matches this branch and the two changed path prefixes. The isolated storage workflow requires isolated-dec16/fixture, a distinct path. No changed native, Maven, storage, SQLite, forward-fix or reusable caller inputs. Publication requires separate review and actual run verification.
