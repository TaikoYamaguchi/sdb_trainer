# Sourced after the existing host namespace, API, package hashes and adb guards.
affected="$RUNNER_TEMP/affected-122.apk"
stable_uid=
verify_installed() {
  local version="$1" expected="$2" remote uid actual digest
  remote=$("${guest[@]}" shell pm path "$pkg" | tr -d '\r')
  [[ "$remote" =~ ^package:/data/app/[^[:space:]]+/base\.apk$ ]]
  "${guest[@]}" pull "${remote#package:}" "$RUNNER_TEMP/installed.apk"
  cmp "$expected" "$RUNNER_TEMP/installed.apk"
  "${guest[@]}" shell dumpsys package "$pkg" > "$RUNNER_TEMP/installed-package.txt"
  grep -Eq "^[[:space:]]*versionCode=$version[[:space:]]" "$RUNNER_TEMP/installed-package.txt"
  actual=$("${guest[@]}" shell pm list packages -U "$pkg" | tr -d '\r')
  [[ "$actual" =~ ^package:com\.tk_lck\.supero[[:space:]]uid:([0-9]+)$ ]]
  uid="${BASH_REMATCH[1]}"
  if [[ -n "$stable_uid" ]]; then test "$uid" = "$stable_uid"; fi
  stable_uid="$uid"
  digest=$(sha256sum "$RUNNER_TEMP/installed.apk" | cut -d' ' -f1)
  echo "U9_INSTALLED cohort=$PRIOR_FORMAT package=$pkg version=$version uid=$uid sha256=$digest $(cat "$prior.cert")"
}

test -z "$("${guest[@]}" shell pm list packages "$pkg" | tr -d '\r')"
printf '%s\n' seed > "$mode"
python3 -B "$recovery/forward_receiver.py" "$mode" > "$RUNNER_TEMP/receiver.log" 2>&1 &
receiver=$!
trap 'kill "$receiver" 2>/dev/null || true' EXIT
for i in $(seq 1 20); do
  if curl --max-time 2 -fsS http://127.0.0.1:19127/lab >/dev/null; then break; fi
  sleep 1
done
"${guest[@]}" install "$prior"
verify_installed 121 "$prior"
launch seed
wait_marker 'U2_LAB_PRIOR_PASS seed'
launch prior-cold
wait_marker 'U2_LAB_PRIOR_PASS prior-cold'
grep -F "U2_LAB_READER_PASS $PRIOR_FORMAT:5" "$RUNNER_TEMP/route.log"

"${guest[@]}" install -r "$affected"
verify_installed 122 "$affected"
launch forward-write
wait_marker 'U9_FORWARD_PASS forward-write'
snapshot() { curl --max-time 5 -fsS http://127.0.0.1:19127/lab/snapshot; }
snapshot > "$RUNNER_TEMP/before-repair.json"
python3 - "$RUNNER_TEMP/before-repair.json" <<'PY'
import json, sys
s = json.load(open(sys.argv[1]))
assert (s["creates"], s["edits"], s["attempts"]) == (1, 1, 2)
w = s["workout"]
assert w["id"] == 731 and w["user_email"] == "prior7@example.invalid"
[routine] = json.loads(w["routinedatas"])
assert routine["name"] == s["marker"] and routine["exercises"][0]["sets"][1]["weight"] == 52
print("U9_RECEIVER", json.dumps(s, ensure_ascii=False))
PY
"${guest[@]}" install -r "$product"
verify_installed 123 "$product"
launch forward-read
wait_marker 'U9_FORWARD_PASS forward-read'
snapshot | cmp "$RUNNER_TEMP/before-repair.json" -
if "${guest[@]}" install -r "$affected" > "$RUNNER_TEMP/downgrade.log" 2>&1; then
  echo "Unexpected acceptance of older version"; exit 1
fi
grep -F INSTALL_FAILED_VERSION_DOWNGRADE "$RUNNER_TEMP/downgrade.log"
verify_installed 123 "$product"
launch forward-read
wait_marker 'U9_FORWARD_PASS forward-read'
snapshot | cmp "$RUNNER_TEMP/before-repair.json" -
echo "U9_FORWARD_COMPLETE cohort=$PRIOR_FORMAT receiver_sha256=$(sha256sum "$RUNNER_TEMP/before-repair.json" | cut -d' ' -f1)"
"${guest[@]}" uninstall "$pkg"
kill "$receiver"
wait "$receiver" || true
trap - EXIT
