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

candidate="$RUNNER_TEMP/candidate/build/app/outputs/flutter-apk/app-release.apk"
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
