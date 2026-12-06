#!/usr/bin/env bash
set -euo pipefail
adb="$ANDROID_HOME/platform-tools/adb"
guest=("$adb" -s emulator-5554)
pkg=com.tk_lck.supero
lab="$PWD/docs/features/supero-stack-upgrade-u2/evidence/android-rehearsal"
apk="$PWD/flutter/build/app/outputs/flutter-apk/app-release.apk"
test -f "$RUNNER_TEMP/u2-verified-product"
sha256sum -c "$RUNNER_TEMP/u2-verified-product"
test "$(ip -o link show | wc -l)" -eq 1
ip -o link show dev lo >/dev/null
if ip -4 route get 192.0.2.1 || ip -6 route get 2001:db8::1; then exit 1; fi
test "$("${guest[@]}" shell getprop ro.build.version.sdk | tr -d '\r')" = 24
# API 24's svc wrapper can terminate before the service is ready after sys.boot_completed.
# Confirm the settings explicitly, and keep the loopback-only host namespace throughout.
for radio in wifi data; do
  setting=wifi_on
  if [[ "$radio" == data ]]; then setting=mobile_data; fi
  settled=0
  for attempt in $(seq 1 8); do
    echo "API24 disable $radio attempt $attempt"
    "${guest[@]}" shell svc "$radio" disable || true
    value=$("${guest[@]}" shell settings get global "$setting" | tr -d '\r' || true)
    if [[ "$value" == 0 ]]; then settled=1; break; fi
    sleep 2
  done
  test "$settled" = 1
done
test -z "$("${guest[@]}" shell pm list packages "$pkg" | tr -d '\r')"
printf '%s\n' new-product > "$RUNNER_TEMP/product-mode"
python3 "$lab/receiver.py" "$RUNNER_TEMP/product-mode" > "$RUNNER_TEMP/product-requests.log" 2>&1 &
receiver=$!
trap 'kill "$receiver" 2>/dev/null || true' EXIT
for attempt in $(seq 1 30); do
  if curl -fsS http://127.0.0.1:19127/lab > "$RUNNER_TEMP/product-target.json"; then break; fi
  sleep 1
done
python3 -c 'import json,sys;assert json.load(open(sys.argv[1]))["mode"]=="new-product"' "$RUNNER_TEMP/product-target.json"
"${guest[@]}" reverse tcp:19127 tcp:19127
"${guest[@]}" install "$apk"
for launch in first cold; do
  "${guest[@]}" shell am force-stop "$pkg"
  "${guest[@]}" logcat -c
  "${guest[@]}" shell am start -W -n "$pkg/.MainActivity"
  ready=0
  for attempt in $(seq 1 35); do
    "${guest[@]}" logcat -d -s 'flutter:I' 'AndroidRuntime:E' > "$RUNNER_TEMP/product-launch.log"
    if grep -Eq 'FATAL EXCEPTION|Unhandled Exception' "$RUNNER_TEMP/product-launch.log"; then
      cat "$RUNNER_TEMP/product-launch.log"; exit 1
    fi
    if "${guest[@]}" shell uiautomator dump /sdcard/u2-ui.xml >/dev/null 2>&1 &&
      "${guest[@]}" shell cat /sdcard/u2-ui.xml | grep -F 'SUPERO' >/dev/null &&
      grep -Fq U2_CALLBACK_RESOLVED "$RUNNER_TEMP/product-launch.log"; then ready=1; break; fi
    sleep 1
  done
  test "$ready" = 1
  echo "U2_PRODUCT_LOGIN_READY $launch API24 PID=$("${guest[@]}" shell pidof "$pkg")"
done
