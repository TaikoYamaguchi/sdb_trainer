# Measurement and rollback record

Issue 14, mono-spec supero-stack-upgrade-u9, implementation Step 7. Parent e1883d8651bff1dca9051993011a7aef31042b7d in the registered issue worktree. Python 3.15.2 on Darwin arm64. These commands describe the original capture. Do not reuse its directory or alter the pinned binding. A new measurement requires fresh private scratch, independent review, verified inputs and a separate binding for its timestamps and hashes.

## Admission

Ran git worktree list, git status -sb, git fetch origin master agent/issue-14-supero-u9, git merge-base --is-ancestor 4d8c1d06775e44975a36cb0940be507ddfe38e85 HEAD, git check-ignore .playspec/, git log --first-parent origin/master --oneline -12, playspec status and playspec prompt --task supero-stack-upgrade-u9 --no-copy. Verified total and phase SHA-256 against the merged U6 handoff. Inspected scripts/package-lock.json (no packages) and found no tracked package.json or npm entry point. Linked scope.md via playspec add-context --task supero-stack-upgrade-u9. No phase completion.

Validation from the worktree root, grouped by purpose. R was created empty with mode 0700 under PJ/scratch. Standard output from each G0 command matched the named [control](../matrix-dec16/) byte for byte before any application, test discovery or daemon use.

```sh
set -eo pipefail
umask 077
D=docs/features/supero-stack-upgrade-u9
M=$D/evidence/matrix-dec16
P=$D/evidence/pg19-dec17
N=$D/evidence/pg-amd64-dec17
R=/Users/chanwook.lee/PJ/scratch/u9-pg-amd64-d784944f
export TMPDIR="$R"
(cd "$P" && shasum -a 256 -c results.sha256)
python3 -B scripts/u6_rehearsal.py negative > "$R/u6.txt"
python3 -B scripts/u8_rehearsal.py negative > "$R/u8.txt"
python3 -B scripts/u0_negative.py > "$R/u0.json"
python3 -B "$M/refusals.py" > "$R/refusals.json"
for f in u6.txt u8.txt u0.json refusals.json; do cmp "$M/$f" "$R/$f"; done
python3 -B scripts/tests/test_u9_gate.py -v > "$R/checker.txt" 2>&1
python3 -B scripts/tests/test_u9_freeze.py -v > "$R/freeze.txt" 2>&1
python3 -B scripts/u9_gate.py --fingerprint
python3 -B scripts/u9_gate.py > "$R/gate.txt" || test $? = 1
cmp "$M/gate.txt" "$R/gate.txt"
df -Pk .
test -S "$HOME/.colima/default/docker.sock"
test "$(docker context inspect colima --format '{{.Endpoints.docker.Host}}')" = "unix://$HOME/.colima/default/docker.sock"
docker --context colima info --format '{{.Name}} {{.OSType}} {{.Architecture}} {{.NCPU}} {{.MemTotal}}'
colima ssh -- df -Pk /var/lib/docker
colima ssh -- grep '^MemAvailable:' /proc/meminfo
colima ssh -- cat /proc/sys/fs/binfmt_misc/status /proc/sys/fs/binfmt_misc/qemu-x86_64
docker --context colima image load --help | grep platform
docker --context colima image inspect --help | grep platform
```

Each `docker --context colima image inspect --platform linux/amd64 "sha256:$id" --format '{{.Id}} {{.Architecture}} {{json .RepoTags}}'` returned no such image for the two child IDs in [scope](scope.md). No fallback pull. The host had 24,614,064 KiB free, Docker 15,060,140 KiB and the VM 4,187,364 KiB available at the initial check. [measure.py](measure.py) records fresh admission before each scan and [runtime.py](runtime.py) calls the same guard before each leg. Both include the full subprocess arguments. U6 verifies the endpoint again before database setup.

## Offline capture

```sh
python3 -B "$P/negative.py" > "$R/prior-negative.txt"
cmp "$P/negative.txt" "$R/prior-negative.txt"
python3 -B "$N/measure.py" "$R" 2>&1 | tee "$R/scan.log"
shasum -a 256 "$R"/{bindings.json,old.tar,new.tar}
for name in old new; do
  jq -e --arg name "$R/$name.tar (debian 13.8)" '[.Results[]|[.Type,.Target]]==[["debian",$name],["gobinary","usr/local/bin/gosu"]]' "$R/$name-scan.json"
  jq '[.Results[]|[.Type,(.Vulnerabilities|length)]]' "$R/$name-scan.json"
  gzip -dc "$N/scan/$name.json.gz" | sed "s|$name.tar|$R/$name.tar|g" | cmp - "$R/$name-scan.json"
done
jq -c '.removed[]' "$R/bindings.json" | cmp - "$P/scan/removed.jsonl"
jq -e --slurpfile r "$P/out/report.json" 'all(.removed[]; . as $row | [$r[0].amd64.after.packages | to_entries[] | select((.key | split(":")[0])==$row[3]) | .value[0]] == [$row[5]])' "$R/bindings.json"
```

Only the absolute scratch prefix in the archive names was removed for publication. The raw scan hashes in [bindings](scan/bindings.json) use the original path. The prior static negative output matched [all cases](../pg19-dec17/negative.txt). Scans used the prior local blobs and database read-only, with new archives and a private DB copy. No registry calls or tag resolution.

## AMD64 runtime

```sh
python3 -B "$N/negative.py" "$R/bindings.json" | tee "$R/negative.txt"
python3 -B "$N/runtime.py" "$R" 2>&1 | tee "$R/runtime.log"
cmp "$N/db/run.txt" "$P/db/run.txt"
jq -es '.[0].initial==.[1].initial and .[1].committed==.[2].initial and ([.[].owner]|unique|length)==3 and all(.[]; .checks=="passed" and .cleanup=="absent by owned resource names" and .network_members==1 and .published_ports==0)' "$N/db/"{control,rebuild,backout}.json
printf '1:alpha,2:서울,3:café' | shasum -a 256
printf '1:alpha,2:서울,3:café,4:after-cut' | shasum -a 256
(cd "$N" && shasum -a 256 -c results.sha256)
```

The drivers ran on the parent with the exact hashes in results.sha256. Both exited zero. The eight new [identity refusals](negative.txt) include index, sibling manifest, config, wrong architecture, OS, tag, reordered layers and a missing layer. No calls to the daemon for those refusals. The live legs used only verified untagged local child IDs and explicit linux/amd64 on load, inspect and create. No image removal. The new untagged images remain cached. PostgreSQL dumps were kept in process memory. The receipts preserve lengths and hashes.

## Inverse and exclusions

After committing the evidence, checked the unchanged failing gate and reversed the entire branch delta from this job in a separate private index. Only this evidence directory and the U9 result link changed. The earlier product and qualification files remain at the same bytes. The DB backout is the third synthetic leg.

```sh
base=e1883d8651bff1dca9051993011a7aef31042b7d
git diff --check "$base" HEAD
git diff --name-only "$base" HEAD
python3 -B scripts/u9_gate.py > "$R/final-gate.txt" || test $? = 1
cmp "$M/gate.txt" "$R/final-gate.txt"
git diff --binary "$base" HEAD > "$R/inverse.patch"
(
  export GIT_INDEX_FILE="$R/private-index"
  git read-tree HEAD
  git apply --cached --reverse --check "$R/inverse.patch"
  git apply --cached --reverse "$R/inverse.patch"
  test "$(git write-tree)" = 98dcd52b4124f9df4a4f83653b38d2cac58d03a7
)
```

Reviewed push paths and reusable workflow calls in all eight workflows. Only supero-u9.yml matches. No CI retries. Skipped new network acquisition, ARM64 execution, native AMD64 tests, full U6 suite/data, PG12 migration, application and worker tests, U7 overlays, joined startup, load and field tests. This scope preserves the pin and compares only the two immutable AMD64 children. No auxiliary execution, personal or live data, provider, device, simulator, signing, production access, PR, merge or release.
