# Reproduce the evidence comparison

Run from the registered issue worktree at the reviewed evidence commit with full Git history. The inputs are fixed at 941d3258. Do not interpret output as verification of another checkout. Local environment was Darwin arm64, Python 3.15.2, with 28 GiB free at preflight. No build or dependency installation. There is no tracked package.json. PlaySpec remained active in mono-spec implementation.

## Source and gate

Ran `git fetch origin master agent/issue-14-supero-u9`, `git status -sb`, `git worktree list`, `git merge-base --is-ancestor 4d8c1d06775e44975a36cb0940be507ddfe38e85 HEAD`, `git merge-base --is-ancestor origin/master HEAD`, `git check-ignore .playspec/`, `playspec status` and `playspec prompt --no-copy`. Inspected `git diff --stat e9306fe4..HEAD` at 941d3258. All 16 reported paths belong to the published Maven change and handoff. No other worktree changes or competing implementation observed. No PlaySpec rollback or completion.

Merged total and phase SHA-256s from `shasum -a256 docs/features/supero-stack-upgrade/supero-stack-upgrade_{total_spec,phase_plan}.md` match [the U9 source bindings](../../spec.md), including the later G5 handoff. The current spec, plan and recovery digests are in [reviewed_documents](comparison.json).

The recorded scratch directory was `../scratch/u9-matrix-bc611e`. Use a fresh scratch directory for replay. Run G0 first. These commands use standard Python with assertions enabled. U0's disabled Firebase control expects no rejection and no effect. The trace observes the ordered U6/U8 exceptions, the migration sentinel child exit and parent audit events. No Docker or application start.

```sh
M=docs/features/supero-stack-upgrade-u9/evidence/matrix-dec16
S=$(mktemp -d "$PWD/../scratch/u9-matrix.XXXXXX")
export TMPDIR="$S"
python3 -B scripts/u6_rehearsal.py negative > "$S/u6.log"
python3 -B scripts/u8_rehearsal.py negative > "$S/u8.log"
python3 -B scripts/u0_negative.py > "$S/u0.json"
cmp "$S/u0.json" "$M/u0.json"
python3 -B scripts/tests/test_u9_gate.py -v
python3 -B scripts/tests/test_u9_freeze.py -v
python3 -B scripts/u9_gate.py --fingerprint
python3 -B scripts/u9_gate.py > "$S/gate.log" || test "$?" = 1
cmp "$S/gate.log" "$M/gate.txt"
python3 -B "$M/refusals.py" | cmp "$M/refusals.json" -
python3 -B "$M/compare.py" | cmp "$M/comparison.json" -
```

G0 returned zero for [64 controls](u6.txt) and [12 refusals](u8.txt). The [11 checker cases](checker.txt) include stale candidate and review, skip, empty, substituted or missing identity, absent case, missing approval, changed receipt and wrong observed outcome. All [six freeze tests](freeze.txt) passed. The gate returned 1 with all 18 lines preserved. The comparison exits zero only for the completed offline checks. Its output must be compared byte for byte. The typed comparison is descriptive and never writes a gate input.

## Native and hosted observations

Ran `python3 -B "$M/native.py" ../scratch/u9-cache-a2413d | cmp "$M/native.json" -`. Four previously downloaded, digest-verified GitHub ZIPs and the Android job log were available. No extraction to the worktree. The ZIP names are artifact IDs 17004860671, 17004451405, 17003929454 and 17003325542 with suffix .zip. The log is 153434398697.log. Without these input files only the committed projection can be replayed. Do not substitute a new run. Source hashes and exact ZIP member names are in [hosted.json](../image-cache-dec16/hosted.json).

Read each of the 14 GitHub logs by ID using `gh api repos/TaikoYamaguchi/sdb_trainer/actions/jobs/$id/logs --allow-escape-sequences` with stdout captured in memory. SHA-256 matched [all recorded digests](log-digests.json). The initial default gh output refused terminal escapes and produced no usable bytes. No raw log is published. A reproducible check is below.

```sh
python3 -B - "$M" <<'PY'
from pathlib import Path
import hashlib, json, subprocess, sys
m = Path(sys.argv[1])
for job, expected in json.loads((m/'log-digests.json').read_bytes()).items():
    data = subprocess.check_output(['gh', 'api', f'repos/TaikoYamaguchi/sdb_trainer/actions/jobs/{job}/logs',
                                    '--allow-escape-sequences'])
    assert hashlib.sha256(data).hexdigest() == expected
    if job == '153490144824':
        assert all(line in data for line in (m/'gate.txt').read_bytes().splitlines())
PY
```

While preparing the comparison, initial checks exposed the storage fork outside flutter/, the root node in the dependency graph and blank lines plus process frames in Flutter streams. The final parser handles those inputs explicitly. The first OpenAPI comparison included the status envelope. The corrected comparison checks status 200 and compares the body. The image index and config were initially compared to each other. The final check compares index, manifest, config and layers with their respective sources. No underlying receipt or gate changed.

## Inverse and trigger check

Use an unused private index under scratch. These commands reverse only this documentation change in that index. The expected original tree is `9fef25cfd8761dff674c6db6ae0d14f285533477`. Keep all evidence and the historical pair available. For an actual documentation correction, publish a separately reviewed follow-up. Never change the product to make the old fingerprint match.

```sh
base=941d3258d77cf9af2ddd186b59a708f33926c7d4
git diff --check "$base" HEAD
git diff --name-only "$base" HEAD
git diff --binary "$base" HEAD > "$S/inverse.patch"
(
  export GIT_INDEX_FILE="$S/private-index"
  git read-tree HEAD
  git apply --cached --reverse "$S/inverse.patch"
  test "$(git write-tree)" = "$(git rev-parse "$base^{tree}")"
)
```

Reviewed all eight workflow definitions, push filters and reusable workflow callers. Only supero-u9.yml accepts this branch's result.md and evidence/matrix-dec16 files. No path matches a native build, storage, SQLite, update or forward-fix trigger. Verify the actual run and SHA independently after publication.

**Not run** — backend discovery or import, database and service execution, new Flutter projections or builds, network solves, scanners, unchanged CI reruns, device or simulator access, signers, provider calls, operational checks and auxiliary execution. Existing machine streams resolve the identity question. Recreating missing field observations would require new runtime or field measurements beyond this offline scope. All prior failures and historical limits remain in force.
