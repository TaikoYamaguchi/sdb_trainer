#!/usr/bin/env bash
set -euo pipefail
test "$API" = 30
test "$PWD" = "$RUNNER_TEMP/product-checkout"
test "$(readlink /proc/self/ns/net)" != "${U2_RUNNER_NETNS:?}"
test "$(ip -o link show | wc -l)" -eq 1
ip -o link show dev lo >/dev/null
if ip -4 route get 192.0.2.1 || ip -6 route get 2001:db8::1; then exit 1; fi
adb="$ANDROID_HOME/platform-tools/adb"
test "$("$adb" devices | awk 'NR>1 && NF {print $1,$2}')" = 'emulator-5554 device'
guest() { timeout --kill-after=5s 90s "$adb" -s emulator-5554 "$@" | tr -d '\r'; }
test "$(guest shell getprop ro.kernel.qemu)" = 1
test "$(guest shell getprop ro.build.version.sdk)" = 30
test "$(guest shell getprop ro.product.cpu.abi)" = x86_64
out="$RUNNER_TEMP/cache-receipts"
pkg=com.tk_lck.supero
test -z "$(guest shell pm list packages "$pkg")"
for phase in 0 1 2 3; do
  side=previous
  if [[ $phase = 1 ]]; then side=candidate; fi
  apk="$RUNNER_TEMP/$side.apk"
  sha256sum -c "$out/$side.sha256"
  if [[ $phase != 0 ]]; then
    guest shell am force-stop "$pkg"
    if guest shell pidof "$pkg"; then exit 1; fi
  fi
  if [[ $phase != 3 ]]; then
    guest install -r "$apk" | grep -Fx Success
  fi
  actual=$(guest shell pm path "$pkg")
  [[ "$actual" =~ ^package:/data/app/[^[:space:]]+/base.apk$ ]]
  hash=$(guest shell sha256sum "${actual#package:}" | cut -d' ' -f1)
  test "$hash" = "$(cut -d' ' -f1 "$out/$side.sha256")"
  identity=$(guest shell pm list packages -U "$pkg")
  [[ "$identity" =~ ^package:com\.tk_lck\.supero\ uid:[0-9]+$ ]]
  if [[ $phase = 0 ]]; then original=$identity; fi
  test "$identity" = "$original"
  guest logcat -c
  # This probe has no Flutter view. Require a new live PID and its phase-specific
  # SQL receipt below, without waiting for a first display that may never occur.
  guest shell am start -n "$pkg/.MainActivity"
  for attempt in {1..60}; do
    pid=$(guest shell pidof "$pkg" || true)
    if [[ "$pid" =~ ^[0-9]+$ ]]; then
      guest logcat -d --pid="$pid" -v raw -s flutter:I > "$RUNNER_TEMP/cache-log"
      if grep -Fq 'U9_SQLITE FAIL' "$RUNNER_TEMP/cache-log"; then
        cat "$RUNNER_TEMP/cache-log"
        exit 1
      fi
      if grep -Fq 'U9_SQLITE PASS' "$RUNNER_TEMP/cache-log"; then break; fi
    fi
    sleep 1
  done
  [[ "$pid" =~ ^[0-9]+$ ]]
  test "$pid" = "$(guest shell pidof "$pkg")"
  receipt="$out/phase-$phase.txt"
  grep 'U9_SQLITE' "$RUNNER_TEMP/cache-log" | tee "$receipt"
  test "$(grep -c 'U9_SQLITE PASS' "$receipt")" = 1
  grep -F "U9_SQLITE PASS $phase $side $pid fresh=" "$receipt"
  if [[ $phase != 0 ]]; then grep -F "U9_SQLITE SQL $phase " "$receipt"; fi
  echo "$identity pid=$pid apk=$hash" >> "$receipt"
done
# Fields are package, UID, PID and installed APK digest, in that order.
awk '
  /^package:/ {
    if (NF != 4 || $3 !~ /^pid=[0-9]+$/ || $4 !~ /^apk=[0-9a-f]+$/ || seen[$3]++) exit 1
    apk[++n]=$4
  }
  END { if (n!=4 || apk[1]==apk[2] || apk[1]!=apk[3] || apk[1]!=apk[4]) exit 1 }
' "$out"/phase-{0,1,2,3}.txt
guest shell am force-stop "$pkg"
guest uninstall "$pkg" | grep -Fx Success
test -z "$(guest shell pm list packages "$pkg")"
echo '4/4 launches verified and test package removed' | tee "$out/completed.txt"
