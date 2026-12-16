# Measurement record and evidence backout

The implementation parent was 22f513b8dd58b722e63bf57dae4a085bda5131f5 on agent/issue-14-supero-u9. Python 3.15.2, curl 8.7.1, local Colima linux/aarch64. No tracked package.json. scripts/package-lock.json has an empty packages object. No npm entry point. All paths below use the registered worktree. The new files were reviewed at this parent before execution. The scripts deliberately refuse a different HEAD or runtime binding. Do not rerun in the recorded directory.

## Repository and G0

Ran git worktree list, git fetch origin master agent/issue-14-supero-u9, git status -sb, git merge-base --is-ancestor 4d8c1d06775e44975a36cb0940be507ddfe38e85 HEAD, git check-ignore .playspec/, playspec status and playspec prompt --task supero-stack-upgrade-u9 --no-copy. Reviewed merged source hashes against the U6 handoff. Linked the two scope files with playspec add-context. No task creation or phase completion.

The following are the validation commands, grouped by purpose. S was newly created mode 0700 under PJ/scratch. The four G0 outputs matched [matrix-dec16](../matrix-dec16/) exactly, including zero observed parent socket and Docker attempts. No discovery, app import or DB access preceded them.

```sh
set -eo pipefail
D=docs/features/supero-stack-upgrade-u9
M=$D/evidence/matrix-dec16
N=$D/evidence/pg19-dec17
S=/Users/chanwook.lee/PJ/scratch/u9-pg19-45160
export TMPDIR="$S"
python3 -B scripts/u6_rehearsal.py negative > "$S/u6.txt"
python3 -B scripts/u8_rehearsal.py negative > "$S/u8.txt"
python3 -B scripts/u0_negative.py > "$S/u0.json"
python3 -B "$M/refusals.py" > "$S/refusals.json"
for f in u6.txt u8.txt u0.json refusals.json; do cmp "$M/$f" "$S/$f"; done
python3 -B scripts/tests/test_u9_gate.py -v > "$S/checker.txt" 2>&1
python3 -B scripts/tests/test_u9_freeze.py -v > "$S/freeze.txt" 2>&1
python3 -B scripts/u9_gate.py --fingerprint
python3 -B scripts/u9_gate.py > "$S/gate.txt" || test "$?" = 1
cmp "$M/gate.txt" "$S/gate.txt"
```

The [checker](checker.txt) passed 11 tests including missing, stale and skipped cases. The [freeze](freeze.txt) passed six. Fingerprint d2f9d9ea947231d82228c839180148b4a56cc651d0b979ff4616bdfc4eedfa7f. The actual [qualification](gate.txt) exited 1.

## One original capture

The drivers record the exact subprocess arguments. The preflight checks the default local socket before Docker access, including engine, CPU, free host disk, Docker filesystem and VM available memory. The scan and each DB leg rechecked G0. The profile size used for scheduling came from du -sk only. No old profile access through a daemon.

```sh
df -Pk .
du -sk ../.u8-18d103bc64
test -S "$HOME/.colima/default/docker.sock"
test "$(docker context inspect colima --format '{{.Endpoints.docker.Host}}')" = "unix://$HOME/.colima/default/docker.sock"
docker --context colima info --format '{{.Name}} {{.OSType}} {{.Architecture}} {{.NCPU}} {{.MemTotal}}'
colima ssh -- df -Pk /var/lib/docker
colima ssh -- grep '^MemAvailable:' /proc/meminfo
python3 -B "$N/collect.py" "$S" 2>&1 | tee "$S/collect.log"
python3 -B "$N/negative.py" | tee "$S/negative.txt"
python3 -B "$N/compare.py" "$S" "$S/out"
python3 -B "$N/archives.py" "$S" 2>&1 | tee "$S/scan.log"
python3 -B "$N/runtime.py" "$S" > "$S/runtime.log" 2>&1
```

All five exited zero. [Ten negative controls and overlay test](negative.txt) include invalid platform selection, paths, status, ancestry, missing inputs, size, hash and diff ID. The comparison uses one label per descriptor. Layer arrays contain expanded bytes, entries, whiteouts and opaque directories. The inventories are gzip JSON mapping path to type, hash or link, mode, UID and GID. Hard links include target and content hash. Package values pair version with the optional Debian source field. The [manifest](results.sha256) binds the 43 measured files. Under pg19-dec17 run `shasum -a 256 -c results.sha256` to check these without a registry, scanner or Docker.

Read-only image inspections used `docker --context colima image inspect "sha256:$id" --format '{{.Id}} {{.Architecture}}'` for both index and both ARM64 child IDs. Initially only the control index was available by ID. The runtime checks the precise [binding](scan/bindings.json), loads the untagged rebuild with no external pull and creates each server by ID with --pull=never. A new capture will have a different timestamp and scan hashes. Review and rebind a new measurement separately. Never replace an old receipt. The binaries, databases, images, bearer and dump bytes are excluded from Git.

## Source and security comparisons

```sh
for rev in 431640c75318610961eabb6417cd3ea8140c643f 5f4fd2610c1a678ef1bc7ec2962e39f32d895387; do
  curl -q -fsS --proto '=https' --max-time 35 "https://api.github.com/repos/docker-library/postgres/contents/19/trixie?ref=$rev" -o "$S/source/$rev.json"
  for f in Dockerfile docker-ensure-initdb.sh docker-entrypoint.sh; do
    curl -q -fsS --proto '=https' --max-time 35 "https://raw.githubusercontent.com/docker-library/postgres/$rev/19/trixie/$f" -o "$S/source/$rev-$f"
    test "$(git hash-object "$S/source/$rev-$f")" = "$(jq -r --arg f "$f" '.[]|select(.name==$f)|.sha' "$S/source/$rev.json")"
  done
done
diff -U0 -L 431640c/docker-entrypoint.sh -L 5f4fd26/docker-entrypoint.sh "$S/source/"*docker-entrypoint.sh || test "$?" = 1
for id in CVE-2026-107494 CVE-2026-124709 CVE-2026-124851 CVE-2026-136270; do
  curl -q -fsS --proto '=https' --max-time 30 "https://security-tracker.debian.org/tracker/$id" -o "$S/$id.html"
done
```

The official source listing and tracker hashes bind the original requests. Public responses may change. For each tracker page the trixie and trixie-security rows were read from the captured HTML. The scanner database was the verified Uvicorn snapshot from 2026-12-16 01:11 UTC. The published reports omit only the absolute scratch prefix. Decompress and substitute the original prefix to reproduce the raw scan hashes.

```sh
export LC_ALL=C
for name in old new; do
  gzip -dc "$N/scan/$name.json.gz" | sed "s|$name.tar|$S/$name.tar|g" | cmp - "$S/$name-scan.json"
  jq -c '.Results[] as $r | $r.Vulnerabilities[] | [$r.Type,.VulnerabilityID,.Severity,.PkgName,.InstalledVersion,(.FixedVersion//"")]' "$S/$name-scan.json" | sort > "$S/$name.rows"
  side=before
  if test "$name" = new; then side=after; fi
  jq -ens --arg side "$side" --slurpfile r "$N/out/report.json" '[inputs[] | select(.[0]=="debian") | . as $row | select(([$r[0].arm64[$side].packages|to_entries[]|select((.key|split(":")[0])==$row[3])|.value[0]] != [$row[4]]))] == []' "$S/$name.rows"
done
comm -23 "$S/old.rows" "$S/new.rows" | cmp - "$N/scan/removed.jsonl"
comm -13 "$S/old.rows" "$S/new.rows"
jq -e -s --slurpfile r "$N/out/report.json" 'all(.[]; . as $row|[$r[0].arm64.after.packages|to_entries[]|select((.key|split(":")[0])==$row[3])|.value[0]] == [$row[5]])' "$N/scan/removed.jsonl"
jq -c '.images[]|select(.ref|startswith("postgres:19"))|.findings[]|[.[0],.[1],.[2],.[3],(.[4]//"")]' "$D/evidence/image-advisories.json" | sort > "$S/historic.rows"
jq -c '.[1:]' "$S/old.rows" | sort > "$S/current.rows"
comm -3 "$S/historic.rows" "$S/current.rows"
printf '1:alpha,2:서울,3:café' | shasum -a 256
printf '1:alpha,2:서울,3:café,4:after-cut' | shasum -a 256
```

Compared control initial to rebuild initial and rebuild committed to backout initial with jq equality. Excluded only values, checksum, ordering and sequence for the pre/post invariant comparison. Both UTF8 digests match [run.txt](db/run.txt).

## Inverse and exclusions

Only U9 evidence and the U9 result link changed. No product or data change to undo. To verify reversal use a disposable index outside the worktree and keep the evidence commits.

```sh
base=22f513b8dd58b722e63bf57dae4a085bda5131f5
git diff --check "$base" HEAD
git diff --name-only "$base" HEAD
git diff --binary "$base" HEAD > "$S/inverse.patch"
(
  export GIT_INDEX_FILE="$S/private-index"
  git read-tree HEAD
  git apply --cached --reverse --check "$S/inverse.patch"
  git apply --cached --reverse "$S/inverse.patch"
  test "$(git write-tree)" = b4959ea7a6d677837c738193c1e0f715263ce710
)
```

Reviewed all eight push workflows. Only supero-u9.yml matches this branch and evidence area. No reusable workflow caller matches. No requested rerun. Skipped product repin, full U6 suite/data and application migrations, PG12, U7 overlays, U8/U9 joined and load for the reasons in [the decision](result.md). No AMD64 execution or scan, mobile rebuilds, real accounts, providers, devices, simulators, signers, live DB, auxiliary data, operations, merge or release.
