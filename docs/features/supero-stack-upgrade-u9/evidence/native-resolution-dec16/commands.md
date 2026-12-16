# Reproduction and rollback

From the registered worktree with full history, Python 3.15.2 and assertions enabled. Use private scratch under PJ. The source revision is 0e31384951e303098a5437b59f9e7d92edf5f806. The new scripts live at the evidence revision.

Ran `git fetch origin master agent/issue-14-supero-u9`, `git worktree list`, `git status -sb`, `git merge-base --is-ancestor 4d8c1d06775e44975a36cb0940be507ddfe38e85 HEAD`, `git check-ignore .playspec/`, `playspec status` and `playspec prompt --task supero-stack-upgrade-u9 --no-copy`. The 52 changed paths since PlaySpec's e9306fe4 checkpoint match the published Maven, matrix and isolated receipt commits. No workflow rollback or completion. Merged source SHA-256 values matched the U6 handoff in the U9 spec. No tracked package.json. scripts/package-lock.json lists no packages.

## Local checks

The original scratch directory was ../scratch/u9-native-6b9baa. Use a fresh equivalent. All four G0 results matched the pinned controls before discovery. Parent observations recorded no socket connections or Docker processes. The [11 checker tests](checker.txt) include stale and skipped evidence. The [six freeze checks](freeze.txt) include stage substitution. The [negative controls](negative.txt) rejected same-length changes to private copies and disabled assertions. The actual gate exited 1 and matched all 18 historical lines.

```sh
set -eo pipefail
D=docs/features/supero-stack-upgrade-u9
M=$D/evidence/matrix-dec16
N=$D/evidence/native-resolution-dec16
C=../scratch/u9-cache-a2413d
S=$(mktemp -d "$PWD/../scratch/u9-native.XXXXXX")
export TMPDIR="$S"
python3 -B scripts/u6_rehearsal.py negative > "$S/u6.txt"
python3 -B scripts/u8_rehearsal.py negative > "$S/u8.txt"
python3 -B scripts/u0_negative.py > "$S/u0.json"
python3 -B "$M/refusals.py" > "$S/refusals.json"
for file in u6.txt u8.txt u0.json refusals.json; do cmp "$M/$file" "$S/$file"; done
python3 -B "$N/plugins.py" "$C" | cmp "$N/plugins.json" -
python3 -B "$N/reconcile.py" "$C" | cmp "$N/crosswalk.json" -
python3 -B "$N/negatives.py" "$C"
python3 -B scripts/tests/test_u9_gate.py -v
python3 -B scripts/tests/test_u9_freeze.py -v
python3 -B scripts/u9_gate.py --fingerprint
python3 -B scripts/u9_gate.py > "$S/gate.txt" || test "$?" = 1
cmp "$M/gate.txt" "$S/gate.txt"
```

The optional recapture via plugins.py needs system Ruby for YAML and both retained synthetic projections under C. It refuses other raw plugin file hashes. The committed sanitized capture allows replay of reconcile.py without those projections. The comparator needs four existing ZIPs named by artifact ID and 153434398697.log. Each archive and member is checked against [hosted.json](../image-cache-dec16/hosted.json). The [hash inventory](crosswalk.json) also covers the log, selected tar members, locks, sources and GitHub records. Compare the entire output byte for byte.

## GitHub reads

The first log request refused terminal escapes. The raw retry went only to a private file. It matched the retained job log byte for byte. The four local ZIP sizes and digests matched the fresh [GitHub metadata](artifacts.json). No new native jobs requested.

```sh
repo=TaikoYamaguchi/sdb_trainer
for run in 49801455418 49801455360; do
  gh api "repos/$repo/actions/runs/$run/artifacts" --jq '[.artifacts[]|{id,digest,size_in_bytes,head:.workflow_run.head_sha}]' > "$S/$run.json"
done
jq -s 'add|sort_by(.id)' "$S"/498*.json | cmp "$N/artifacts.json" -
gh api --allow-escape-sequences "repos/$repo/actions/jobs/153434398697/logs" > "$S/153434398697.log"
cmp "$S/153434398697.log" "$C/153434398697.log"
```

## Inverse and triggers

Restore the original tree in a private index. This removes only this evidence directory and the result link. Use a reviewed follow-up for any later correction. No reset or shared cleanup.

```sh
base=0e31384951e303098a5437b59f9e7d92edf5f806
git diff --check "$base" HEAD
git diff --name-only "$base" HEAD
git diff --binary "$base" HEAD > "$S/inverse.patch"
(
  export GIT_INDEX_FILE="$S/private-index"
  git read-tree HEAD
  git apply --cached --reverse --check "$S/inverse.patch"
  git apply --cached --reverse "$S/inverse.patch"
  test "$(git write-tree)" = 30e1e9c8afd58b9d96dfbfddd32d3afa9d633442
)
```

Reviewed all eight workflows including the reusable update caller. Only supero-u9.yml matches the branch and changed paths. No storage, Maven, forward-fix, native or SQLite trigger. Verify the published SHA and actual qualification run independently.

Skipped backend tests and imports, DB and service access, Flutter builds or new solves, the earlier 75 observations, device and simulator commands, signing, provider requests, scanners, auxiliary execution and reruns. This scope examines pre-existing evidence and checksums only.
