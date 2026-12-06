#!/usr/bin/env bash
set -euo pipefail
adb="$ANDROID_HOME/platform-tools/adb"
guest=(timeout --kill-after=5s 90s "$adb" -s emulator-5554)
pkg=com.tk_lck.supero
lab="$PWD/docs/features/supero-stack-upgrade-u2/evidence/android-rehearsal"
apk="$PWD/flutter/build/app/outputs/flutter-apk/app-release.apk"
test -f "$RUNNER_TEMP/u2-verified-product"
sha256sum -c "$RUNNER_TEMP/u2-verified-product"
test "$(ip -o link show | wc -l)" -eq 1
ip -o link show dev lo >/dev/null
if ip -4 route get 192.0.2.1 || ip -6 route get 2001:db8::1; then exit 1; fi
test "$("${guest[@]}" shell getprop ro.build.version.sdk | tr -d '\r')" = 24
# boot_guest verified the actual emulator process is in the loopback-only namespace.
# Guest radio services are optional on API 24. No host transport reaches the Internet.
for radio in wifi data; do
  timeout 8 "${guest[@]}" shell svc "$radio" disable || echo "API24 svc $radio unavailable"
done
test -z "$("${guest[@]}" shell pm list packages "$pkg" | tr -d '\r')"
printf '%s\n' new-product > "$RUNNER_TEMP/product-mode"
python3 "$lab/receiver.py" "$RUNNER_TEMP/product-mode" > "$RUNNER_TEMP/product-requests.log" 2>&1 &
receiver=$!
trap 'kill "$receiver" 2>/dev/null || true' EXIT
for attempt in $(seq 1 30); do
  if curl --max-time 4 -fsS http://127.0.0.1:19127/lab > "$RUNNER_TEMP/product-target.json"; then break; fi
  sleep 1
done
python3 -c 'import json,sys;assert json.load(open(sys.argv[1]))["mode"]=="new-product"' "$RUNNER_TEMP/product-target.json"
echo "API24 verifying the guest loopback forward"
for attempt in 1 2 3; do
  if timeout 15 "${guest[@]}" reverse tcp:19127 tcp:19127 &&
     timeout 10 "${guest[@]}" reverse --list | grep -E 'tcp:19127 tcp:19127$'; then break; fi
  if [[ "$attempt" = 3 ]]; then exit 1; fi
  timeout 15 "${guest[@]}" wait-for-device
done
echo "API24 transferring the verified release APK"
remote_apk=/data/local/tmp/supero-u2-release.apk
"${guest[@]}" push "$apk" "$remote_apk"
echo "API24 installing the transferred APK"
timeout --kill-after=5s 240s "$adb" -s emulator-5554 shell pm install "$remote_apk" | tr -d '\r' | grep -Fx Success
"${guest[@]}" shell rm "$remote_apk"
echo "API24 verifying installed package"
"${guest[@]}" shell pm path "$pkg" | grep -F 'package:'
current_pid=""
start_process() {
  local label="$1" previous="$current_pid"
  "${guest[@]}" shell am force-stop "$pkg"
  "${guest[@]}" logcat -c
  "${guest[@]}" shell am start -n "$pkg/.MainActivity"
  for attempt in $(seq 1 50); do
    current_pid=$("${guest[@]}" shell pidof "$pkg" | tr -d '\r' || true)
    if [[ "$current_pid" =~ ^[0-9]+$ && "$current_pid" != "$previous" ]]; then
      echo "U2_API24_PROCESS mode=$label previous=${previous:-none} pid=$current_pid"
      return 0
    fi
    sleep 0.2
  done
  echo "No new main process for $label"
  "${guest[@]}" logcat -d -s 'AndroidRuntime:E' | tail -40
  return 1
}
app_log() {
  "${guest[@]}" logcat -v threadtime -d -s 'flutter:I' 'SuperoLab:I' 'AndroidRuntime:E' |
    awk -v pid="$current_pid" '$3 == pid'
}
for launch in first cold; do
  start_process "$launch"
  ready=0
  for attempt in $(seq 1 35); do
    app_log > "$RUNNER_TEMP/product-launch.log"
    if grep -Eq 'FATAL EXCEPTION|Unhandled Exception' "$RUNNER_TEMP/product-launch.log"; then
      cat "$RUNNER_TEMP/product-launch.log"; exit 1
    fi
    if grep -Fq 'U2_PROVIDER_REJECTIONS 4 native_calls=0' "$RUNNER_TEMP/product-launch.log" &&
      grep -Fq U2_CALLBACK_RESOLVED "$RUNNER_TEMP/product-launch.log" &&
      timeout 10 "${guest[@]}" shell uiautomator dump /sdcard/u2-ui.xml >/dev/null 2>&1 &&
      "${guest[@]}" shell cat /sdcard/u2-ui.xml | grep -F 'SUPERO' >/dev/null; then ready=1; break; fi
    sleep 1
  done
  if [[ "$ready" != 1 ]]; then
    cat "$RUNNER_TEMP/product-launch.log"
    "${guest[@]}" logcat -d -s 'ActivityManager:I' 'DEBUG:E' 'libc:E' 'linker:E' 'FlutterJNI:I' 'FirebaseApp:I' | tail -70
    exit 1
  fi
  grep -E 'U2_PROVIDER_REJECTIONS|U2_CALLBACK_RESOLVED' "$RUNNER_TEMP/product-launch.log"
  echo "U2_PRODUCT_LOGIN_READY $launch API24 PID=$current_pid"
done

# On a fresh unauthenticated account exercise the real login button and native delegate.
# This .invalid origin is owned solely by the disposable app. Select it on this
# guest as the user-selected link handler if API 24 offers domain preferences.
"${guest[@]}" shell pm set-app-link --user 0 "$pkg" always || true
"${guest[@]}" shell pm resolve-activity --brief -a android.intent.action.VIEW -c android.intent.category.BROWSABLE -d https://supero-u2-auth.invalid/oauth/authorize || true
printf '%s\n' kakao-cancel > "$RUNNER_TEMP/product-mode"
start_process kakao-cancel
host_denial=0
for attempt in $(seq 1 45); do
  app_log > "$RUNNER_TEMP/product-cancel.log"
  if grep -Eq 'FATAL EXCEPTION|U2_KAKAO_CANCEL_FAILED' "$RUNNER_TEMP/product-cancel.log"; then
    cat "$RUNNER_TEMP/product-cancel.log"
    "${guest[@]}" shell dumpsys activity activities | grep -E 'mResumedActivity|mFocusedActivity' || true
    "${guest[@]}" logcat -d -s 'ActivityManager:I' | grep -E 'START|Displayed' | tail -30 || true
    exit 1
  fi
  if grep -Fq U2_KAKAO_CANCEL_PASS "$RUNNER_TEMP/product-cancel.log"; then break; fi
  # If Android presents its generic browser/chooser for the .invalid origin,
  # return a denial to the real receiver while the authentic SDK is awaiting it.
  if (( attempt >= 5 && host_denial == 0 )) &&
     grep -Fq U2_KAKAO_NATIVE_REQUEST "$RUNNER_TEMP/product-cancel.log" &&
     ! grep -Fq U2_KAKAO_TEST_DENIAL "$RUNNER_TEMP/product-cancel.log"; then
    "${guest[@]}" shell dumpsys activity activities > "$RUNNER_TEMP/product-task.txt"
    "${guest[@]}" logcat -d -s 'ActivityManager:I' > "$RUNNER_TEMP/product-intents.txt"
    if grep -Fq 'com.kakao.sdk.flutter.auth.CustomTabsActivity' "$RUNNER_TEMP/product-task.txt" &&
       grep -Eq 'mResumedActivity.*(ResolverActivity|com.android.browser|com.android.chrome)' "$RUNNER_TEMP/product-task.txt" &&
       grep -Fq 'https://supero-u2-auth.invalid' "$RUNNER_TEMP/product-intents.txt"; then
      host_denial=1
      "${guest[@]}" shell am start -a android.intent.action.VIEW -c android.intent.category.BROWSABLE \
        -p "$pkg" -d 'kakao00000000000000000000000000000007://oauth?error=access_denied'
      echo "U2_KAKAO_DEVICE_DENIAL delivered to waiting SDK via package-scoped VIEW"
    fi
  fi
  sleep 1
done
if ! grep -Fq U2_KAKAO_CANCEL_PASS "$RUNNER_TEMP/product-cancel.log"; then
  cat "$RUNNER_TEMP/product-cancel.log"
  "${guest[@]}" shell dumpsys activity activities | grep -E 'mResumedActivity|mFocusedActivity' || true
  exit 1
fi
native_denials=$(grep -c U2_KAKAO_TEST_DENIAL "$RUNNER_TEMP/product-cancel.log" || true)
test "$((host_denial+native_denials))" = 1
test "$(grep -c U2_KAKAO_BUTTON_PRESSED "$RUNNER_TEMP/product-cancel.log")" = 1
test "$(grep -c U2_KAKAO_NATIVE_REQUEST "$RUNNER_TEMP/product-cancel.log")" = 1
test "$(grep -c U2_KAKAO_TYPED_ACCESS_DENIED "$RUNNER_TEMP/product-cancel.log")" = 1
test "$(grep -c U2_KAKAO_CANCEL_PASS "$RUNNER_TEMP/product-cancel.log")" = 1
grep -E 'U2_KAKAO_(BUTTON_PRESSED|NATIVE_REQUEST|TEST_DENIAL|TYPED_ACCESS_DENIED|CANCEL_PASS)' "$RUNNER_TEMP/product-cancel.log"
