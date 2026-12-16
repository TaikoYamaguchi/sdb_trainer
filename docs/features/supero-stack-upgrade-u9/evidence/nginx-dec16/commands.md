# Rehearsal commands and exclusions

This record uses the registered issue worktree and PJ/scratch/u9-nginx-666c6c (W). The [control archive](control.tar.gz) contains the projection and control drivers. The [candidate archive](candidate.tar.gz) contains the adapted private driver, test records and replay checks. The original absolute paths identify this run. Use fresh destinations, verify the private profile and prior shutdown, and rebind all revisions and hashes before any rerun. Never point these drivers at another daemon. No npm entry point exists. scripts/package-lock.json contains an empty packages object.

## Control

The published revision is 7494d8d1115cc61dd9e1cae330139cc8a3eebbe8. The source projection contains 161 allowlisted Git paths and the reviewed synthetic security stub. The control compares all 25 driver members against [the published hashes](../builder-dec16/drivers-members.json) and all eight nginx-trial entries against scratch/u9-builder-0251b0. The independent reviewer repeated this comparison. The first control invocation shared a log with its child. original-mixed.log preserves that file. The repeat split their outputs.

```sh
df -h .
shasum -a 256 docs/features/supero-stack-upgrade-u9/evidence/builder-dec16/drivers.tar.gz
cd "$W"
python3 -B project.py 7494d8d1115cc61dd9e1cae330139cc8a3eebbe8 ../../sdb-u9-nginx-666c6c-control
python3 -B negative.py
(cd ../../sdb-u9-nginx-666c6c-control && python3 -B scripts/u6_rehearsal.py negative && python3 -B scripts/u8_rehearsal.py negative)
python3 -B control.py 7494d8d1115cc61dd9e1cae330139cc8a3eebbe8 > control-driver.log 2>&1
```

control.py repeats the negatives before starting the private profile. It then runs race.py inside the projection. The fixture barrier delays the entrypoint until after the unmodified request. No second request follows release.

## Harness and integration

The five harness files are from 46de6e6f5d053f59cd24d7d8dd3d08d7bae11988. Revision 11ce2144599bae7b4d7dfe2c1b0375333508e057 adds only the test file. In scratch, rev holds the harness commit. The test command ran on the new test bytes before commit and the reviewer reran it on the committed file.

```sh
cd "$W"
python3 -B project.py "$(cat rev)" ../../sdb-u9-nginx-666c6c-candidate
python3 -B candidate-negative.py
python3 -B make.py
python3 -B pinned.py > pinned.log 2>&1
python3 -B receipt-test.py
python3 -B inverse.py > inverse.json
python3 -B reconcile.py > reconciliation.json
```

make.py adapts the published builder driver. pinned.py rechecks both negative guards before VM startup, rejects ambient Docker transport and checks the local profile, disk, Compose binary, empty inventory and archived inputs. delay.py holds the disposable entrypoint through one observed listener miss and releases it before curl. The joined-run.py variant of scripts/u9_stack.py uses the measured archive in place of a new build. It verifies staged source, inspects live service identities and captures the synthetic journal. It preserves all U8 calls, service waits and journey assertions. The observer, fault injection and inverse are offline checks. receipt-test.py exercises the actual U9 receipt writer with a simulated partial transfer and cleanup failure. inverse.py runs git apply --reverse --check and git apply --reverse on the six script paths in scratch. reconcile.py checks the completed live run against the published [joined receipt hashes](../builder-dec16/joined-members.json).

From the issue worktree, with TMPDIR under W for test temporaries, the focused command and gate wrapper were

```sh
TMPDIR="$W/tmp" python3 -B scripts/tests/test_u8_nginx.py -v
git diff --check 7494d8d1 HEAD
bash "$W/gate.sh"
```

The wrapper runs these commands in order. The last command exits 1. The qualification matrix and CI workflow are unchanged.

```sh
python3 -B scripts/u6_rehearsal.py negative
python3 -B scripts/u8_rehearsal.py negative
python3 -B scripts/tests/test_u9_freeze.py -v
python3 -B scripts/tests/test_u9_gate.py
python3 -B scripts/u9_gate.py
```

This harness-only comparison did not repeat the clean image build, dependency solves, vulnerability scan, full PG12/19 pytest suites, independent worker fault matrix, ABBA load, mobile builds, Flutter tests or analyzer. Prior results retain their original scope. No signed installation, physical device, real OAuth or push provider, operational database, representative staging or production recovery, real CSV, notebook, deployment, store submission or merge was attempted.
