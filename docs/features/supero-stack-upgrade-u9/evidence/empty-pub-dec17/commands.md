# Reproduction and backout

The measurement ran once in the registered issue worktree at fb0a849b1b944fce8d9f264033e4891c9ab85d54 with the new scripts present as proposed evidence. Only the offline comparator is needed to review the checked-in captures. Use Python 3.15.2 with assertions, system Ruby for safe YAML parsing and full Git history.

## Recorded controls

Ran `git worktree list`, `git status -sb`, `git fetch origin master agent/issue-14-supero-u9`, `git merge-base --is-ancestor 4d8c1d06775e44975a36cb0940be507ddfe38e85 HEAD`, `git check-ignore .playspec/`, `playspec status` and `playspec prompt --task supero-stack-upgrade-u9 --no-copy`. The 65 changed paths since the PlaySpec e9306fe4 checkpoint were published Maven workflows and U9 documentation. The merged source hashes match the U6 decision in the U9 spec. No task reset or completion. No package.json exists and scripts/package-lock.json has an empty packages map.

The original private directory was PJ/scratch/u9-empty-pub-7351. The following uses a fresh equivalent for the local controls. Compare all four G0 files first.

```sh
set -eo pipefail
D=docs/features/supero-stack-upgrade-u9
M=$D/evidence/matrix-dec16
N=$D/evidence/empty-pub-dec17
S=$(mktemp -d "$(cd ../scratch && pwd)/u9-pub.XXXXXX")
export TMPDIR="$S"
python3 -B scripts/u6_rehearsal.py negative > "$S/u6.txt"
python3 -B scripts/u8_rehearsal.py negative > "$S/u8.txt"
python3 -B scripts/u0_negative.py > "$S/u0.json"
python3 -B "$M/refusals.py" > "$S/refusals.json"
for f in u6.txt u8.txt u0.json refusals.json; do cmp "$M/$f" "$S/$f"; done
python3 -B scripts/tests/test_u9_gate.py -v
python3 -B scripts/tests/test_u9_freeze.py -v
python3 -B scripts/u9_gate.py --fingerprint
python3 -B scripts/u9_gate.py > "$S/gate.txt" || test "$?" = 1
cmp "$M/gate.txt" "$S/gate.txt"
python3 -B "$N/negatives.py" "$S" | cmp "$N/negative.txt" -
python3 -OB "$N/negatives.py" "$S" 2> "$S/optimized.txt" || test "$?" = 1
cmp "$N/optimized.txt" "$S/optimized.txt"
python3 -B "$N/reconcile.py" | cmp "$N/comparison.txt" -
```

## Original collection only

The following commands describe the capture. They require the original parent, pre-reviewed drivers, G0 files, macOS sandbox, a private APFS copy of the pinned SDK and the original control receipt under PJ/scratch. The comparator above uses the existing records without network access.

```sh
df -h .
python3 -B "$N/measure.py" "$S" > "$S/driver.log" 2>&1
```

The wrapper returned 1 at the final array comparison. It ran the following three commands in order. See [measurement.json](measurement.json) for exact arguments, environment boundaries in [measure.py](measure.py), direct exits and log hashes.

```sh
flutter --version --machine
flutter pub get --enforce-lockfile
flutter pub get --offline --enforce-lockfile
```

The [driver transcript](driver.txt) removes the absolute repository prefix. Original SHA-256 was aa030a79ff0e38fc4db973f7cfc91a73c5a9bdc60efb9a8426b188fc78b162d0. The [SDK output](sdk.json) removes flutterRoot. Both get logs are unmodified. All three stderr streams were empty. The two gzip files contain the complete relative-root inventories and parsed graphs. Decompress before checking the capture hashes. The comparator reconstructs both original Dart graph digests before any comparison by name.

For PyPI, the two project endpoints were queried first, then the three release endpoints. Each file was saved under S with slashes replaced by hyphens. Compare project release files against the version response, including yanks, timestamps and digests. Compare latest metadata and engineering wheel hashes with backend/runtime.lock. The [extract](pypi.json) retains collection times and raw response digests. Later registry responses can change.

```sh
for item in firebase-admin httpx firebase-admin/7.8.0 httpx/0.29.0 httpx/0.28.1; do
  curl -q --fail --silent --show-error --proto '=https' --max-time 45 \
    "https://pypi.org/pypi/$item/json" -o "$S/${item//\//-}.json"
done
```

Skipped other solves, outdated, app execution, widget and analyzer reruns, native builds, device or simulator access, providers, signing, backend imports and suites, DB and service operations, advisory scans, auxiliary execution and CI reruns. No scope to repeat those historical observations.

## Inverse and triggers

Reverse only this evidence delta in a private index. No tracked product or lock needs backout. A later correction requires its own review.

```sh
base=fb0a849b1b944fce8d9f264033e4891c9ab85d54
git diff --check "$base" HEAD
git diff --name-only "$base" HEAD
git diff --binary "$base" HEAD > "$S/inverse.patch"
(
  export GIT_INDEX_FILE="$S/private-index"
  git read-tree HEAD
  git apply --cached --reverse --check "$S/inverse.patch"
  git apply --cached --reverse "$S/inverse.patch"
  test "$(git write-tree)" = 6e10a0027f3570f669c716b3c6697698f386f9a0
)
```

Reviewed all eight push definitions. Only supero-u9.yml matches this branch and evidence delta. The update workflow has no matching push or forward-fix caller. No U3, storage, SQLite or other native job is requested.
