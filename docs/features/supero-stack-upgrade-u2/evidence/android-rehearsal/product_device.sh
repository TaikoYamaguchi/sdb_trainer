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
# The guest runs in a loopback-only host namespace. Enforce a second, per-app
# network boundary before its first launch, including when this image has no Wi-Fi service.
"${guest[@]}" root
"${guest[@]}" wait-for-device
test "$("${guest[@]}" shell id -u | tr -d '\r')" = 0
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
"${guest[@]}" reverse tcp:19127 tcp:19127
"${guest[@]}" install "$apk"
uid=$("${guest[@]}" shell dumpsys package "$pkg" | sed -n 's/.*userId=\([0-9][0-9]*\).*/\1/p' | head -1)
[[ "$uid" =~ ^[0-9]+$ ]] && ((uid >= 10000)) || exit 1
for family in iptables ip6tables; do
  "${guest[@]}" shell "$family" -I OUTPUT 1 ! -o lo -m owner --uid-owner "$uid" -j REJECT
  "${guest[@]}" shell "$family" -C OUTPUT ! -o lo -m owner --uid-owner "$uid" -j REJECT
done
echo "Application UID $uid restricted to loopback for IPv4 and IPv6"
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
    if timeout 12 "${guest[@]}" shell uiautomator dump /sdcard/u2-ui.xml >/dev/null 2>&1 &&
      "${guest[@]}" shell cat /sdcard/u2-ui.xml | grep -F 'SUPERO' >/dev/null &&
      grep -Fq U2_CALLBACK_RESOLVED "$RUNNER_TEMP/product-launch.log"; then ready=1; break; fi
    sleep 1
  done
  test "$ready" = 1
  echo "U2_PRODUCT_LOGIN_READY $launch API24 PID=$("${guest[@]}" shell pidof "$pkg")"
done

# On a fresh unauthenticated account exercise the real login button and native delegate.
printf '%s\n' kakao-cancel > "$RUNNER_TEMP/product-mode"
"${guest[@]}" shell am force-stop "$pkg"
"${guest[@]}" logcat -c
"${guest[@]}" shell am start -W -n "$pkg/.MainActivity"
for attempt in $(seq 1 45); do
  "${guest[@]}" logcat -d -s 'flutter:I' 'SuperoLab:I' 'AndroidRuntime:E' > "$RUNNER_TEMP/product-cancel.log"
  if grep -Eq 'FATAL EXCEPTION|U2_KAKAO_CANCEL_FAILED' "$RUNNER_TEMP/product-cancel.log"; then
    cat "$RUNNER_TEMP/product-cancel.log"; exit 1
  fi
  if grep -Fq U2_KAKAO_CANCEL_PASS "$RUNNER_TEMP/product-cancel.log"; then break; fi
  sleep 1
done
test "$(grep -c U2_KAKAO_TEST_DENIAL "$RUNNER_TEMP/product-cancel.log")" = 1
test "$(grep -c U2_KAKAO_CANCEL_PASS "$RUNNER_TEMP/product-cancel.log")" = 1
grep -E 'U2_KAKAO_(TEST_DENIAL|CANCEL_PASS)' "$RUNNER_TEMP/product-cancel.log"
