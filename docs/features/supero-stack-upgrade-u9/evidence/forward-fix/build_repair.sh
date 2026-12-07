#!/usr/bin/env bash
set -euo pipefail
control=af95d62016af1c6c4df9568e9d65cbd55b4bab74
repair=c9d43ad86ab872b4d5ca0bb048e6c5a442263d24
screen=flutter/lib/pages/exercise/each_workout_search.dart
here="$PWD/docs/features/supero-stack-upgrade-u9/evidence/forward-fix"
lab="$PWD/docs/features/supero-stack-upgrade-u2/evidence/android-rehearsal"
apk="$PWD/flutter/build/app/outputs/flutter-apk/app-release.apk"
prior="$RUNNER_TEMP/prior/build/app/outputs/flutter-apk/app-release.apk"
affected="$RUNNER_TEMP/affected-122.apk"
sha256sum -c "$RUNNER_TEMP/u2-verified-product"
cp "$apk" "$affected"
cmp "$apk" "$affected"
cp "$here/../analyzer/workout_discard_test.dart" flutter/test/u9_forward_discard_test.dart
# Record both observed counters before the original assertions, including on the failing build.
python3 - <<'PY'
from pathlib import Path
p = Path('flutter/test/u9_forward_discard_test.dart')
anchor = '      expect(workouts.restored, action'
s = p.read_text()
assert s.count(anchor) == 1
p.write_text(s.replace(anchor, """      print('U9_DISCARD ${action.name} restored=${workouts.restored} filters=${search.filterUpdates}');
""" + anchor))
PY
sha256sum flutter/test/u9_forward_discard_test.dart
for rev in "$control" "$repair"; do
  if [[ "$rev" == "$repair" ]]; then
    git restore --source="$repair" --worktree -- "$screen"
  fi
  git show "$rev:$screen" | cmp - "$screen"
  echo "U9_SCREEN $rev $(sha256sum "$screen")"
  result=0
  (cd flutter && flutter test --no-pub --machine test/u9_forward_discard_test.dart) > "$RUNNER_TEMP/$rev.jsonl" || result=$?
  python3 "$here/widget_result.py" "$rev" "$result" "$RUNNER_TEMP/$rev.jsonl"
done
(cd flutter && bash "$lab/gradle_retry.sh" flutter build apk --release --target-platform=android-x64 --build-number=123 --no-pub)
tools=$(find "$ANDROID_HOME/build-tools" -name apksigner | sort -V | tail -1 | xargs dirname)
"$tools/apksigner" verify --print-certs "$apk" | grep -F 'certificate SHA-256 digest:' > "$RUNNER_TEMP/repair-cert"
diff -u "$prior.cert" "$RUNNER_TEMP/repair-cert"
"$ANDROID_HOME/cmdline-tools/latest/bin/apkanalyzer" manifest print "$apk" > "$RUNNER_TEMP/repair-manifest.xml"
"$tools/aapt2" dump resources "$apk" > "$RUNNER_TEMP/repair-resources.txt"
python3 "$lab/verify_product.py" "$apk" "$RUNNER_TEMP/repair-manifest.xml" "$RUNNER_TEMP/repair-resources.txt" 123
sha256sum "$prior" "$affected" "$apk" | tee "$RUNNER_TEMP/u2-verified-product"
test "$(cut -d' ' -f1 "$RUNNER_TEMP/u2-verified-product" | sort -u | wc -l)" -eq 3
