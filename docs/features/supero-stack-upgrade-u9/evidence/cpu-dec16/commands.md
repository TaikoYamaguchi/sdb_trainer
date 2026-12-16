# CPU measurement verification record

Issue 14, branch agent/issue-14-supero-u9, workflow mono-spec, task supero-stack-upgrade-u9, run run_supero_stack_upgrade_ee6e6869, item item_run_supero_stack_upgrade_ee6e6869_phase_10, job job_20261216T110202Z_9c1b38726525. Run from the registered sdb_trainer-issue-14 worktree. F denotes docs/features/supero-stack-upgrade-u9/evidence/isolated-dec16/fixture and S denotes ../scratch/u9-cpu-9c1b38. No tracked package.json. scripts/package-lock.json has no packages.

## Control and review

- Ran `git fetch origin master agent/issue-14-supero-u9`, `git worktree list`, `git status -sb`, `git merge-base --is-ancestor 4d8c1d06775e44975a36cb0940be507ddfe38e85 HEAD`, `gh pr list --state merged`, `git check-ignore .playspec/` and `shasum -a 256` on both merged sources. Verified the U6 source revision and merged PRs 16–24. The PlaySpec checkpoint at e608df5d preceded the two published health commits. Reviewed the 12 changed paths, verified the prior candidate manifest with `shasum -a 256 -c` and matched the job log. The worktree and origin agreed at d1dc2203.
- Ran `playspec status`, `playspec prompt --no-copy` in each phase, `playspec phase --task supero-stack-upgrade-u9 --set implementation_plan_patch --yes`, `playspec complete --expected-phase implementation_plan_patch --no-copy --quiet`, then `playspec complete --expected-phase implementation_plan_validate --result approved --no-copy --quiet` after the [independent report](plan-review.json). Linked context with `playspec add-context --task supero-stack-upgrade-u9 <file>`. Step 7 remains active.
- Retrieved the pinned [Apple source](control.md) with curl and checked CPU formatting. Ran `python3 -B "$F/test_device.py"`, `PYTHONPATH=$F python3 -B "$S/control.py"` using the documented sweep, and `LC_ALL=C /usr/bin/top -l 2 -s 5 -n 0 | grep '^CPU usage:'` on local Darwin. No local simulator command.

## Offline candidate

The first development run failed one of 58 tests. The new log assertion expected silence at the admission deadline. The thirtieth six-second round correctly emitted a timing failure. Raw SHA-256 ab5b5763093a319973ba136550ec68718b21252fbecfdc70cbfb04dd9576585e. Updated the expectation and retained the zero-creation and timing assertions.

Ran these commands on the [recorded candidate](offline.json). The qualification command returned 1. Compared its 18 lines byte-for-byte with the previous health result.

```sh
python3 -B "$F/test_device.py" -v
python3 -B scripts/u6_rehearsal.py negative
python3 -B scripts/u8_rehearsal.py negative
python3 -B flutter/tool/verify_storage_source.py
python3 -B scripts/tests/test_u9_gate.py
python3 -B "$S/check.py"
python3 -B scripts/u9_gate.py
cmp "$S/gate" ../scratch/u9-health-dda807/gate
git diff --check d1dc2203 HEAD
git diff --binary 8aa28c71 HEAD -- "$F" > "$S/inverse.patch"
( export GIT_INDEX_FILE="$S/rollback.index"
  git read-tree HEAD
  git apply --cached -R "$S/inverse.patch"
  git write-tree )
git rev-parse '8aa28c71^{tree}'
PYTHONPATH=$F python3 -B -c 'import device,time; print(device.sample(time.monotonic()+15))'
```

The input check used Python hashlib on every inputs.json source, local storage and cached Darwin 0.4.3 file. Compared the fixture build, manifest, Pub recipe and lock and the storage workflow with Git blobs from d1dc2203. Compared Git trees for Flutter, local storage and workflows. The local sample reads only resource aggregates.

## CI and exclusions

Used `gh api repos/TaikoYamaguchi/sdb_trainer/actions/jobs/<id>`, the corresponding runs endpoint and `gh api --allow-escape-sequences repos/TaikoYamaguchi/sdb_trainer/actions/jobs/<id>/logs`. Check push revision, first attempt, steps, log SHA-256 and selected observations. Compare the branch ref, master ancestry, changed paths and decoded GitHub blobs with Git and disk. Preserve private raw logs outside Git.

Skipped local simulator use, all reruns, U3 and full app builds, app analyzer and suite, Android, signing and physical upgrades, live providers, backend discovery, DB, operational exercises, release and merge. No app, workflow, plugin, lock or gate changes. No earlier device or runner was contacted.
