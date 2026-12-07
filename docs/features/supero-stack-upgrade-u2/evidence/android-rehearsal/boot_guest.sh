#!/usr/bin/env bash
set -euo pipefail
image="system-images;android-${API};default;x86_64"
manager="$ANDROID_HOME/cmdline-tools/latest/bin"
adb="$ANDROID_HOME/platform-tools/adb"
emu="$ANDROID_HOME/emulator/emulator"
# Release Gradle worker memory after both artifacts have been generated.
if [[ -x "$RUNNER_TEMP/product-checkout/flutter/android/gradlew" ]]; then
  bash "$RUNNER_TEMP/product-checkout/flutter/android/gradlew" --stop
fi
test -c /dev/kvm
sudo setfacl -m "u:$(id -un):rw" /dev/kvm
test -r /dev/kvm && test -w /dev/kvm
"$manager/sdkmanager" "emulator" "$image" </dev/null
test -x "$emu"
sudo apt-get -qq update
sudo apt-get -qy install --no-install-recommends libpulse0
test -d "$ANDROID_HOME/system-images/android-${API}/default/x86_64"
"$emu" -version
"$emu" -accel-check
export ANDROID_USER_HOME="$RUNNER_TEMP/supero-android"
export ANDROID_EMULATOR_HOME="$ANDROID_USER_HOME"
export ANDROID_AVD_HOME="$ANDROID_USER_HOME/avd"
mkdir -p "$ANDROID_AVD_HOME"
printf 'no\n' | "$manager/avdmanager" create avd -n supero_test -k "$image" --device pixel --path "$ANDROID_AVD_HOME/supero_test.avd"
"$manager/avdmanager" list avd
ls -la "$ANDROID_AVD_HOME"
if [[ ! -e "$ANDROID_AVD_HOME/supero_test.ini" ]]; then
  test -s "$ANDROID_AVD_HOME/supero_test.avd/config.ini"
  printf 'avd.ini.encoding=UTF-8\npath=%s\ntarget=android-%s\n' "$ANDROID_AVD_HOME/supero_test.avd" "$API" > "$ANDROID_AVD_HOME/supero_test.ini"
fi
"$emu" -list-avds | grep -Fx supero_test
sudo ip netns add supero-offline
sudo ip -n supero-offline link set lo up
cat > "$RUNNER_TEMP/supero-offline-boot.sh" <<'OFFLINE_BOOT'
set -euo pipefail
adb="$ANDROID_HOME/platform-tools/adb"
emu="$ANDROID_HOME/emulator/emulator"
ip -br link
test "$(ls /sys/class/net | wc -l)" -ge 1
test "$(ip -o link show | wc -l)" -eq 1
ip -o link show dev lo >/dev/null
if ip -4 route get 192.0.2.1; then exit 1; fi
if ip -6 route get 2001:db8::1; then exit 1; fi
# The emulator's user-mode network and the loopback receiver must share the same
# route-less namespace. The runner's normal network namespace must be different.
offline_ns=$(readlink /proc/self/ns/net)
test -n "$U2_RUNNER_NETNS" && test "$offline_ns" != "$U2_RUNNER_NETNS"
"$adb" start-server
echo "Starting API $API; test target has no application or data"
"$emu" -avd supero_test -port 5554 -cores 2 -memory 1536 -skin 720x1280 -no-window -no-audio -no-boot-anim -no-snapshot -gpu swiftshader_indirect -accel on >"$RUNNER_TEMP/supero-emulator.log" 2>&1 &
emu_pid=$!
trap 'kill "$emu_pid" 2>/dev/null || true' EXIT
test "$(readlink "/proc/$emu_pid/ns/net")" = "$offline_ns"
echo "Boot monitor PID $emu_pid uses isolated network namespace $offline_ns"
tail -n +1 -F "$RUNNER_TEMP/supero-emulator.log" &
log_pid=$!
trap 'kill "$emu_pid" "$log_pid" 2>/dev/null || true' EXIT
free -h
deadline=$((SECONDS+360))
booted=""
while (( SECONDS < deadline )); do
  if ! kill -0 "$emu_pid" 2>/dev/null; then tail -35 "$RUNNER_TEMP/supero-emulator.log"; exit 1; fi
  booted=$(timeout --kill-after=3s 12s "$adb" -s emulator-5554 shell getprop sys.boot_completed 2>/dev/null | tr -d '\r' || true)
  echo "Boot sample $SECONDS; completed=$booted"
  if [[ "$booted" == 1 ]]; then break; fi
  sleep 5
done
if [[ "$booted" != 1 ]]; then tail -35 "$RUNNER_TEMP/supero-emulator.log"; exit 1; fi
actual=$("$adb" -s emulator-5554 shell getprop ro.build.version.sdk | tr -d '\r')
echo "Booted guest reports SDK $actual"
test "$actual" = "$API"
"$adb" -s emulator-5554 shell getprop ro.product.cpu.abi
test "$(readlink "/proc/$emu_pid/ns/net")" = "$offline_ns"
test "$(ip -o link show | wc -l)" -eq 1
test -z "$(ip -4 route show default)$(ip -6 route show default)"
echo "Boot verified on Android API $actual in emulator network namespace $offline_ns with only lo and no outside routes"
case "$U2_DEVICE_TEST" in
  prior) cd "$RUNNER_TEMP/reviewed"; runner=device.sh ;;
  update|forward) cd "$RUNNER_TEMP/product-checkout"; runner=product_update_device.sh ;;
  product) cd "$RUNNER_TEMP/product-checkout"; runner=product_device.sh ;;
  *) exit 1 ;;
esac
bash "docs/features/supero-stack-upgrade-u2/evidence/android-rehearsal/$runner"

OFFLINE_BOOT
sudo ip netns exec supero-offline sudo -u "$(id -un)" env U2_RUNNER_NETNS="$(readlink /proc/self/ns/net)" HOME="$HOME" PATH="$PATH" ANDROID_HOME="$ANDROID_HOME" ANDROID_USER_HOME="$ANDROID_USER_HOME" ANDROID_EMULATOR_HOME="$ANDROID_EMULATOR_HOME" ANDROID_AVD_HOME="$ANDROID_AVD_HOME" RUNNER_TEMP="$RUNNER_TEMP" API="$API" PRIOR_FORMAT="${PRIOR_FORMAT:-}" U2_DEVICE_TEST="$U2_DEVICE_TEST" bash "$RUNNER_TEMP/supero-offline-boot.sh"
sudo ip netns delete supero-offline
