#!/usr/bin/env bash
set -euo pipefail
guest=(timeout --kill-after=5s 90s "$ANDROID_HOME/platform-tools/adb" -s emulator-5554)
pkg=com.tk_lck.supero
lab="$PWD/docs/features/supero-stack-upgrade-u2/evidence/android-rehearsal"
prior="$RUNNER_TEMP/prior/build/app/outputs/flutter-apk/app-release.apk"
product="$PWD/flutter/build/app/outputs/flutter-apk/app-release.apk"
test "$(ip -o link show | wc -l)" -eq 1
ip -o link show dev lo >/dev/null
if ip -4 route get 192.0.2.1 || ip -6 route get 2001:db8::1; then exit 1; fi
test "$("${guest[@]}" shell getprop ro.build.version.sdk | tr -d '\r')" = 30
sha256sum -c "$RUNNER_TEMP/u2-verified-product"
"${guest[@]}" shell svc wifi disable
"${guest[@]}" shell svc data disable
mode="$RUNNER_TEMP/product-mode"
"${guest[@]}" reverse tcp:19127 tcp:19127
current_pid=
wait_marker() {
  local marker="$1"
  for i in $(seq 1 90); do
    "${guest[@]}" logcat -v threadtime -d -s 'flutter:I' 'AndroidRuntime:E' |
      awk -v pid="$current_pid" '$3 == pid' > "$RUNNER_TEMP/route.log"
    if grep -Eq 'U2_.*FAILED|FATAL EXCEPTION|Unhandled Exception' "$RUNNER_TEMP/route.log"; then
      cat "$RUNNER_TEMP/route.log"; return 1
    fi
    if grep -Fq "$marker" "$RUNNER_TEMP/route.log"; then
      grep -F "$marker" "$RUNNER_TEMP/route.log"
      if [[ "$marker" = 'U2_PRODUCT_UPDATE_PASS product-revoked' ]] && [[ "$launch_mode" = product-logout ]]; then
        grep -F 'U2_TIMER_OBSERVED id=0 present=true' "$RUNNER_TEMP/route.log"
        grep -F 'U2_TIMER_OBSERVED id=0 present=false' "$RUNNER_TEMP/route.log"
      fi
      return 0
    fi
    sleep 1
  done
  cat "$RUNNER_TEMP/route.log"
  cat "$RUNNER_TEMP/receiver.log"
  return 1
}
launch() {
  local last_pid="$current_pid"
  launch_mode="$1"
  echo "Starting application check $launch_mode"
  printf '%s\n' "$1" > "$mode"
  "${guest[@]}" shell am force-stop "$pkg"
  "${guest[@]}" logcat -c
  timeout 20 "${guest[@]}" shell am start -n "$pkg/.MainActivity"
  current_pid=""
  for i in $(seq 1 50); do
    current_pid=$("${guest[@]}" shell pidof "$pkg" | tr -d '\r' || true)
    if [[ "$current_pid" =~ ^[0-9]+$ && "$current_pid" != "$last_pid" ]]; then
      echo "U2_DEVICE_PROCESS mode=$launch_mode previous=${last_pid:-none} pid=$current_pid"
      return 0
    fi
    sleep 0.2
  done
  echo "No new main process for $launch_mode"
  "${guest[@]}" logcat -d -s 'AndroidRuntime:E' | tail -40
  return 1
}
channels() {
  "${guest[@]}" shell dumpsys notification --noredact > "$RUNNER_TEMP/channels.txt"
  python3 "$lab/product_channels.py" channels "$RUNNER_TEMP/channels.txt"
}
if [[ "$U2_DEVICE_TEST" == forward ]]; then
  recovery="$PWD/docs/features/supero-stack-upgrade-u9/evidence/forward-fix"
  source "$recovery/device.sh"
  exit
fi
for scenario in normal expired; do
  test -z "$("${guest[@]}" shell pm list packages "$pkg" | tr -d '\r')"
  printf '%s\n' seed > "$mode"
  python3 "$lab/product_receiver.py" "$mode" > "$RUNNER_TEMP/receiver.log" 2>&1 &
  receiver=$!
  trap 'kill "$receiver" 2>/dev/null || true' EXIT
  for i in $(seq 1 20); do
    if curl --max-time 4 -fsS http://127.0.0.1:19127/lab >/dev/null; then break; fi
    sleep 1
  done
  echo "Installing previous app for $scenario update"
  "${guest[@]}" install "$prior"
  launch seed
  wait_marker 'U2_LAB_PRIOR_PASS seed'
  launch prior-cold
  wait_marker 'U2_LAB_PRIOR_PASS prior-cold'
  channels > "$RUNNER_TEMP/channels-initial.json"
  if [[ "$scenario" == normal ]]; then
    echo "Opening channel settings on the disposable guest"
    "${guest[@]}" shell am start -W -a android.settings.CHANNEL_NOTIFICATION_SETTINGS --es android.provider.extra.APP_PACKAGE "$pkg" --es android.provider.extra.CHANNEL_ID high_importance_channel
    timeout 20 "${guest[@]}" shell uiautomator dump /sdcard/u2-channel.xml
    "${guest[@]}" shell cat /sdcard/u2-channel.xml > "$RUNNER_TEMP/ch-ui.xml"
    read -r x y < <(python3 "$lab/product_channels.py" switch "$RUNNER_TEMP/ch-ui.xml")
    "${guest[@]}" shell input tap "$x" "$y"
    "${guest[@]}" shell input keyevent 4
  fi
  channels > "$RUNNER_TEMP/channels-prior.json"
  cat "$RUNNER_TEMP/channels-prior.json"
  if [[ "$scenario" == normal ]]; then
    python3 -c 'import json,sys;a,b=map(lambda p:json.load(open(p)),sys.argv[1:]);assert a["high_importance_channel"][0]>0 and b["high_importance_channel"][0]==0 and b["high_importance_channel"][1]>0 and a["Supero"]==b["Supero"]' "$RUNNER_TEMP/channels-initial.json" "$RUNNER_TEMP/channels-prior.json"
  fi
  "${guest[@]}" shell am force-stop "$pkg"
  "${guest[@]}" install -r "$product"
  if [[ "$scenario" == normal ]]; then
    launch product-outage
    wait_marker 'U2_PRODUCT_OUTAGE_CLOSED'
    printf '%s\n' product-after-retry > "$mode"
    wait_marker 'U2_PRODUCT_UPDATE_PASS product-after-retry'
    launch product-restore
    wait_marker 'U2_PRODUCT_UPDATE_PASS product-restore'
    launch product-logout
    wait_marker 'U2_PRODUCT_UPDATE_PASS product-revoked'
  else
    launch product-expired
    wait_marker 'U2_PRODUCT_UPDATE_PASS product-expired'
  fi
  launch product-revoked
  wait_marker 'U2_PRODUCT_UPDATE_PASS product-revoked'
  channels > "$RUNNER_TEMP/channels-after.json"
  diff -u "$RUNNER_TEMP/channels-prior.json" "$RUNNER_TEMP/channels-after.json"
  cat "$RUNNER_TEMP/channels-after.json"
  "${guest[@]}" uninstall "$pkg"
  kill "$receiver"
  wait "$receiver" || true
  trap - EXIT
done
