#!/usr/bin/env bash
set -euo pipefail
adb="$ANDROID_HOME/platform-tools/adb"
guest=("$adb" -s emulator-5554)
pkg=com.tk_lck.supero
lab="$PWD/docs/features/supero-stack-upgrade-u2/evidence/android-rehearsal"
mode="$RUNNER_TEMP/u2-rehearsal-mode"
test "$(ip -o link show | wc -l)" -eq 1
ip -o link show dev lo >/dev/null
if ip -4 route get 192.0.2.1 || ip -6 route get 2001:db8::1; then exit 1; fi
test "$("${guest[@]}" shell getprop ro.build.version.sdk | tr -d '\r')" = 30
# This process and adb are both inside the loopback-only host network namespace.
printf '%s\n' seed > "$mode"
python3 "$lab/receiver.py" "$mode" > "$RUNNER_TEMP/fixture.log" 2>&1 &
fixture_pid=$!
trap 'kill "$fixture_pid" 2>/dev/null || true' EXIT
for i in $(seq 1 30); do
  if curl -fsS http://127.0.0.1:19127/lab > "$RUNNER_TEMP/isolation.json"; then break; fi
  sleep 1
done
python3 -c 'import json,sys; assert json.load(open(sys.argv[1])) == {"isolation":"u2-api30-loopback","mode":"seed"}' "$RUNNER_TEMP/isolation.json"
"${guest[@]}" reverse tcp:19127 tcp:19127
test -z "$("${guest[@]}" shell pm list packages "$pkg" | tr -d '\r')"
run_phase() {
  local scenario="$1" marker="$2"
  printf '%s\n' "$scenario" > "$mode"
  "${guest[@]}" shell am force-stop "$pkg"
  "${guest[@]}" logcat -c
  "${guest[@]}" shell am start -W -n "$pkg/.MainActivity"
  for i in $(seq 1 40); do
    "${guest[@]}" logcat -d -s 'flutter:I' 'SuperoLab:I' 'AndroidRuntime:E' > "$RUNNER_TEMP/fault-trace"
    if grep -Eq 'U2_LAB_(FAULT|PRIOR|STORAGE)_FAILED' "$RUNNER_TEMP/fault-trace"; then cat "$RUNNER_TEMP/fault-trace"; return 1; fi
    if grep -Fq "$marker" "$RUNNER_TEMP/fault-trace"; then grep -E 'U2_LAB_(HIT|FAULT_PASS|PRIOR_PASS|STORAGE_PASS)|U2_HISTORICAL_(READER_PASS|STOCK_READ_PASS|FORMAT)' "$RUNNER_TEMP/fault-trace"; return 0; fi
    sleep 1
  done
  cat "$RUNNER_TEMP/fault-trace"
  return 1
}
# Use a separate pristine installation and retain the result independently of the fault tests.
history_status=0
if [[ "$PRIOR_FORMAT" == CBC ]]; then
  set +e
  (
    set -e
  "${guest[@]}" install "$RUNNER_TEMP/prior/build/app/outputs/flutter-apk/app-release.apk"
  run_phase seed 'U2_LAB_PRIOR_PASS seed'
  run_phase prior-cold 'U2_LAB_PRIOR_PASS prior-cold'
  "${guest[@]}" install -r "$RUNNER_TEMP/intermediate/build/app/outputs/flutter-apk/app-release.apk"
  run_phase u1-historical-update 'U2_LAB_PRIOR_PASS u1-historical-update'
  grep -F 'U2_HISTORICAL_READER_PASS' "$RUNNER_TEMP/fault-trace"
  "${guest[@]}" install -r "$RUNNER_TEMP/unmodified-candidate.apk"
  for phase in candidate-import candidate-revoke candidate-cold; do
    run_phase "$phase" "U2_LAB_STORAGE_PASS $phase"
  done
  )
  history_status=$?
  set -e
  echo "Historical update exit $history_status"
  "${guest[@]}" uninstall "$pkg"
  kill "$fixture_pid"
  wait "$fixture_pid" || true
  printf '%s\n' seed > "$mode"
  python3 "$lab/receiver.py" "$mode" > "$RUNNER_TEMP/direct-receiver.log" 2>&1 &
  fixture_pid=$!
  for attempt in $(seq 1 30); do
    if curl -fsS http://127.0.0.1:19127/lab >/dev/null; then break; fi
    sleep 1
  done
fi
"${guest[@]}" install "$RUNNER_TEMP/prior/build/app/outputs/flutter-apk/app-release.apk"
for phase in seed prior-cold; do
  printf '%s\n' "$phase" > "$mode"
  "${guest[@]}" shell am force-stop "$pkg"
  "${guest[@]}" logcat -c
  "${guest[@]}" shell am start -W -n "$pkg/.MainActivity"
  done_flag=0
  for i in $(seq 1 60); do
    "${guest[@]}" logcat -d -s 'flutter:I' 'AndroidRuntime:E' > "$RUNNER_TEMP/prior-log"
    if grep -Fq U2_LAB_PRIOR_FAILED "$RUNNER_TEMP/prior-log"; then cat "$RUNNER_TEMP/prior-log"; exit 1; fi
    if grep -Fq "U2_LAB_PRIOR_PASS $phase" "$RUNNER_TEMP/prior-log"; then done_flag=1;break; fi
    sleep 1
  done
  cat "$RUNNER_TEMP/prior-log"
  test "$done_flag" = 1
done
"${guest[@]}" shell dumpsys notification --noredact > "$RUNNER_TEMP/lab-channels"
grep -m1 -F "mId='high_importance_channel'" "$RUNNER_TEMP/lab-channels"
grep -m1 -F "mId='Supero'" "$RUNNER_TEMP/lab-channels"
echo 'Prior same-package laboratory baseline passed on API 30.'

candidate="$RUNNER_TEMP/unmodified-candidate.apk"
"${guest[@]}" shell am force-stop "$pkg"
"${guest[@]}" install -r "$candidate"
for phase in candidate-import candidate-revoke candidate-cold; do
  printf '%s\n' "$phase" > "$mode"
  "${guest[@]}" shell am force-stop "$pkg"
  "${guest[@]}" logcat -c
  "${guest[@]}" shell am start -W -n "$pkg/.MainActivity"
  passed=0
  for i in $(seq 1 60); do
    "${guest[@]}" logcat -d -s 'flutter:I' 'AndroidRuntime:E' > "$RUNNER_TEMP/storage-log"
    if grep -Fq U2_LAB_STORAGE_FAILED "$RUNNER_TEMP/storage-log"; then cat "$RUNNER_TEMP/storage-log"; exit 1; fi
    if grep -Fq "U2_LAB_STORAGE_PASS $phase" "$RUNNER_TEMP/storage-log"; then passed=1; break; fi
    sleep 1
  done
  cat "$RUNNER_TEMP/storage-log"
  test "$passed" = 1
done
echo 'Same-signer storage adapter update passed.'

# The previous sequence verified the uninstrumented binary. Reset only between the two
# independent lab installs, never between the prior and its corresponding update.
"${guest[@]}" uninstall "$pkg"
kill "$fixture_pid"
wait "$fixture_pid" || true
printf '%s\n' seed > "$mode"
python3 "$lab/receiver.py" "$mode" > "$RUNNER_TEMP/fault-receiver.log" 2>&1 &
fixture_pid=$!
for i in $(seq 1 30); do
  if curl -fsS http://127.0.0.1:19127/lab >/dev/null; then break; fi
  sleep 1
done
"${guest[@]}" install "$RUNNER_TEMP/prior/build/app/outputs/flutter-apk/app-release.apk"
run_phase seed 'U2_LAB_PRIOR_PASS seed'
run_phase prior-cold 'U2_LAB_PRIOR_PASS prior-cold'
"${guest[@]}" install -r "$RUNNER_TEMP/candidate/build/app/outputs/flutter-apk/app-release.apk"
if [[ "$PRIOR_FORMAT" == CBC ]]; then
  for site in before-stage before-pointer after-pointer; do run_phase "$site/activate/legacy" "U2_LAB_HIT $site"; done
  run_phase before-cleanup/inspect/legacy 'U2_LAB_HIT before-cleanup'
fi
for site in before-account before-token before-session-commit; do
  run_phase "$site/activate/legacy" "U2_LAB_HIT $site"
  run_phase none/inspect/legacy 'U2_LAB_FAULT_PASS none/inspect/legacy'
done
for site in precommit-error commit-false-old; do
  run_phase "$site/activate/legacy" "U2_LAB_FAULT_PASS $site/activate/legacy"
  grep -F "U2_LAB_HIT $site" "$RUNNER_TEMP/fault-trace"
  run_phase none/inspect/legacy 'U2_LAB_FAULT_PASS none/inspect/legacy'
done
run_phase none/inspect/legacy 'U2_LAB_FAULT_PASS none/inspect/legacy'
run_phase after-session-commit/activate/legacy 'U2_LAB_HIT after-session-commit'
run_phase none/inspect/active 'U2_LAB_FAULT_PASS none/inspect/active'
for site in before-account before-session-commit; do
  run_phase "$site/revoke/active" "U2_LAB_HIT $site"
  run_phase none/inspect/active 'U2_LAB_FAULT_PASS none/inspect/active'
done
run_phase after-session-commit/revoke/active 'U2_LAB_HIT after-session-commit'
run_phase none/inspect/revoked 'U2_LAB_FAULT_PASS none/inspect/revoked'
for site in commit-false-new sync-error; do
  run_phase "$site/activate/revoked" "U2_LAB_FAULT_PASS $site/activate/revoked"
  grep -F "U2_LAB_HIT $site" "$RUNNER_TEMP/fault-trace"
  run_phase none/inspect/active 'U2_LAB_FAULT_PASS none/inspect/active'
  for old in precommit-error commit-false-old; do
    run_phase "$old/revoke/active" "U2_LAB_FAULT_PASS $old/revoke/active"
    grep -F "U2_LAB_HIT $old" "$RUNNER_TEMP/fault-trace"
    run_phase none/inspect/active 'U2_LAB_FAULT_PASS none/inspect/active'
  done
  run_phase "$site/revoke/active" "U2_LAB_FAULT_PASS $site/revoke/active"
  grep -F "U2_LAB_HIT $site" "$RUNNER_TEMP/fault-trace"
  run_phase none/inspect/revoked 'U2_LAB_FAULT_PASS none/inspect/revoked'
done

for kind in backup stage; do
  run_phase "invalid/$kind" "U2_LAB_FAULT_PASS invalid/$kind"
done

# Fresh app-data directory and Keystore for two real Flutter engines.
"${guest[@]}" uninstall "$pkg"
"${guest[@]}" install "$RUNNER_TEMP/candidate/build/app/outputs/flutter-apk/app-release.apk"
printf '%s\n' multi > "$mode"
"${guest[@]}" logcat -c
"${guest[@]}" shell am start -W -n "$pkg/.MainActivity" --ez u2_multi true
for i in $(seq 1 60); do
  "${guest[@]}" logcat -d -s 'flutter:I' 'AndroidRuntime:E' > "$RUNNER_TEMP/engine-trace"
  if grep -Eq 'U2_LAB_FAULT_FAILED|FATAL EXCEPTION' "$RUNNER_TEMP/engine-trace"; then cat "$RUNNER_TEMP/engine-trace"; exit 1; fi
  if grep -Fq 'U2_LAB_RACE_PASS main' "$RUNNER_TEMP/engine-trace" && grep -Fq 'U2_LAB_RACE_PASS peer' "$RUNNER_TEMP/engine-trace"; then break; fi
  sleep 1
done
for engine in main peer; do grep -F "U2_LAB_RACE_PASS $engine" "$RUNNER_TEMP/engine-trace"; done
run_phase cold-after-multi 'U2_LAB_FAULT_PASS cold-after-multi'
exit "$history_status"
