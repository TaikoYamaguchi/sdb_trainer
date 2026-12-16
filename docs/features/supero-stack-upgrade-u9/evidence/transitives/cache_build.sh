#!/usr/bin/env bash
set -euo pipefail
test "$GITHUB_ACTIONS" = true
test "$GITHUB_REPOSITORY" = TaikoYamaguchi/sdb_trainer
test "$GITHUB_REF" = refs/heads/agent/issue-14-supero-u9
test "$PWD" = "$RUNNER_TEMP/product-checkout"
lab=docs/features/supero-stack-upgrade-u2/evidence/android-rehearsal
probe=docs/features/supero-stack-upgrade-u9/evidence/transitives
previous=55f941cde13c35c8e33be15557bb7cb7b22cce41
out="$RUNNER_TEMP/cache-receipts"
mkdir "$out"
sdk="$RUNNER_TEMP/flutter-sdk"
git clone --depth 1 --branch 3.50.3 https://github.com/flutter/flutter.git "$sdk"
test "$(git -C "$sdk" rev-parse HEAD)" = 493b58a7f990b9f69491a0116208c713946ece77
export JAVA_HOME="$JAVA_HOME_17_X64" PATH="$sdk/bin:$JAVA_HOME_17_X64/bin:$PATH"
# Reuse the regular U2 update projection and its explicit two-day signer.
export U2_PRODUCT_UPDATE=1 U2_TEST_KEYSTORE="$RUNNER_TEMP/pair.jks"
test ! -e "$U2_TEST_KEYSTORE"
keytool -genkeypair -keystore "$U2_TEST_KEYSTORE" -storetype JKS \
  -storepass u2-local-rehearsal -keypass u2-local-rehearsal -alias u2-rehearsal \
  -keyalg RSA -keysize 2048 -validity 2 -dname 'CN=Disposable SQLite Update'
tools=$(find "$ANDROID_HOME/build-tools" -name apksigner | sort -V | tail -1 | xargs dirname)
flutter --version | tee "$out/sdk.txt"
sha256sum "$probe"/cache_* > "$out/probe.sha256"
for side in previous candidate; do
  (
    rev=$GITHUB_SHA
    lock=1f42471b29da4e0100427893672e9a6b93e4a9fb1dcc16d467dbc56d0aced8e0
    if [[ "$side" = previous ]]; then
      rev=$previous
      lock=23ed15491983ec740c258e5f19c704c8b1879d95218c070e4179ee725989c786
      git init "$RUNNER_TEMP/previous/product-checkout"
      cd "$RUNNER_TEMP/previous/product-checkout"
      git remote add origin https://github.com/TaikoYamaguchi/sdb_trainer.git
      git fetch --no-tags --depth=1 --filter=blob:none origin "$rev"
    fi
    git restore --source="$rev" --worktree -- "$lab"/{prepare_product.py,product_probe.dart,gradle_retry.sh,boot_guest.sh}
    git rev-parse "$rev" "$rev:flutter" "$rev:third_party" > "$out/$side.git"
    python3 "$lab/prepare_product.py" "$rev"
    grep -Fx '            signingConfig signingConfigs.rehearsal' flutter/android/app/build.gradle
    cp "$RUNNER_TEMP/product-checkout/$probe/cache_probe.dart" flutter/lib/u9_cache_probe.dart
    retry="$PWD/$lab/gradle_retry.sh"
    cd flutter
    python3 tool/verify_storage_source.py
    echo "$lock  pubspec.lock" | sha256sum -c -
    flutter pub get --enforce-lockfile
    bash "$retry" flutter build apk --release --no-pub --target-platform android-x64 --build-number 122 \
      --target lib/u9_cache_probe.dart --dart-define="PROBE_SIDE=$side"
    echo "$lock  pubspec.lock" | sha256sum -c -
    apk="$RUNNER_TEMP/$side.apk"
    cp build/app/outputs/flutter-apk/app-release.apk "$apk"
    "$tools/apksigner" verify --print-certs "$apk" > "$out/$side.cert"
    "$tools/aapt" dump badging "$apk" > "$out/$side.badging"
    grep -E "^package: name='com.tk_lck.supero' versionCode='122' " "$out/$side.badging"
    # Build Tools 37 prints "V2 Signer:" instead of the older "Signer #1".
    awk '/certificate SHA-256 digest:/ {print $NF}' "$out/$side.cert" | sort -u > "$out/$side.signer"
    test "$(wc -l < "$out/$side.signer")" -eq 1
    grep -Ex '[0-9a-f]{64}' "$out/$side.signer"
    keytool -exportcert -keystore "$U2_TEST_KEYSTORE" -storepass u2-local-rehearsal -alias u2-rehearsal |
      sha256sum | cut -d' ' -f1 | cmp - "$out/$side.signer"
    sha256sum "$apk" > "$out/$side.sha256"
    sha256sum pubspec.lock lib/u9_cache_probe.dart > "$out/$side.inputs"
  )
done
cmp "$out/previous.signer" "$out/candidate.signer"
test "$(wc -l < "$out/previous.signer")" -eq 1
test "$(cut -d' ' -f1 "$out/previous.sha256")" != "$(cut -d' ' -f1 "$out/candidate.sha256")"
# Only this synthetic checkout fills the guest hook. The ordinary API 24 job is separate.
test ! -e "$lab/product_device.sh"
cp "$probe/cache_device.sh" "$lab/product_device.sh"
