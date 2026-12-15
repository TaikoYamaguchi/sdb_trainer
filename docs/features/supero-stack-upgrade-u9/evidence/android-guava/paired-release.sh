#!/usr/bin/env bash
# Run after the synthetic product build in the disposable Android CI runner.
set -euo pipefail
: "${RUNNER_TEMP:?}" "${GITHUB_SHA:?}"
control=db32ba0ec848743e82e9f6db6f63e92edfc235b1
previous=1ac8f7484a71af735524fc816364a077aae00c04
product="$RUNNER_TEMP/product-checkout"
lab=docs/features/supero-stack-upgrade-u2/evidence/android-rehearsal
feature=docs/features/supero-stack-upgrade-u9
output="$RUNNER_TEMP/paired-release"
mkdir "$output"
cd "$product"
git fetch --no-tags --depth=1 --filter=blob:none origin "$control"
git show "$GITHUB_SHA:$feature/evidence/android-guava/inventory.init.gradle" > "$output/inventory.init.gradle"
git show "$control:$feature/evidence/native/maven-3bef523e.json" > "$output/historical.json"

# Only the historical Guava control uses 3.50.2. Both adjacent locks use 3.50.3.
old_sdk="$RUNNER_TEMP/paired-flutter-3.50.2"
git clone --depth 1 --branch 3.50.2 https://github.com/flutter/flutter.git "$old_sdk"
test "$(git -C "$old_sdk" rev-parse HEAD)" = 7ba05ddf9b7af365a5d690bd7c42718d74a17a75
test "$(git -C "$RUNNER_TEMP/flutter-sdk" rev-parse HEAD)" = 493b58a7f990b9f69491a0116208c713946ece77
"$old_sdk/bin/flutter" precache --android

for side in control previous candidate; do
    (
        project="$product"
        sdk="$RUNNER_TEMP/flutter-sdk"
        if [[ "$side" != candidate ]]; then
            revision="$control"
            [[ "$side" != previous ]] || revision="$previous"
            [[ "$side" != control ]] || sdk="$old_sdk"
            project="$RUNNER_TEMP/u9-$side/product-checkout"
            mkdir -p "$project"
            cd "$project"
            git init -q
            git remote add origin https://github.com/TaikoYamaguchi/sdb_trainer.git
            git fetch --no-tags --depth=1 --filter=blob:none origin "$revision"
            git restore --source="$revision" --worktree -- "$lab/prepare_product.py" "$lab/product_cancel.dart" "$lab/ProductCancelActivity.kt"
            python3 "$lab/prepare_product.py" "$revision"
            cd flutter
            "$sdk/bin/flutter" pub get --enforce-lockfile
            # Keep the same Android SDK/build settings with an independently pinned Flutter SDK.
            awk -v sdk="$sdk" '$0 !~ /^flutter\.sdk=/ { print } END { print "flutter.sdk=" sdk }' \
                "$product/flutter/android/local.properties" > android/local.properties
        fi
        export PATH="$sdk/bin:$PATH"
        cd "$project/flutter"
        grep -Fx "flutter.sdk=$sdk" android/local.properties
        gradle=(android/gradlew -p android --console=plain --no-configuration-cache)
        retry="$product/$lab/gradle_retry.sh"
        for build in release debug; do
            [[ "$side" != control || "$build" != debug ]] || continue
            name="$side"
            [[ "$build" != debug ]] || name="$side-debug"
            configuration="${build}RuntimeClasspath"
            bash "$retry" "${gradle[@]}" --init-script "$output/inventory.init.gradle" :app:u9ReleaseInventory "-Pu9Configuration=$configuration" "-Pu9Output=$output/$name.json"
            bash "$retry" "${gradle[@]}" :app:dependencies --configuration "$configuration" > "$output/$name-tree.txt"
            if [[ "$build" == release ]]; then
                bash "$retry" "${gradle[@]}" :app:dependencyInsight --configuration "$configuration" --dependency com.google.guava:guava > "$output/$side-guava.txt"
            fi
        done
    )
done
jq -e '(.maven | length) == 178 and ([.maven[].gav] | unique | length) == 178' "$output/historical.json"
diff -u <(jq -r '.maven[].gav' "$output/historical.json" | sort) <(jq -r '.modules | keys[]' "$output/control.json" | sort)
jq -e -s '.[0].attributes == .[1].attributes' "$output/control.json" "$output/candidate.json"
jq -e '.modules["com.google.guava:guava:31.1-android"].files | map(.sha256) == ["32ac2ed709d96d278b5d2e3e5cea178fa4939939c525fb647532f013308db309"]' "$output/control.json"
jq -e '.modules["com.google.guava:guava:33.8.0-android"].files | map(.sha256) == ["c88b3bd93382316b00a387b629d2cc2620119e16c46554b07fa14e9aa07f990e"]' "$output/candidate.json"
jq -e '(.modules | length) == 177' "$output/previous.json"
for name in previous previous-debug candidate candidate-debug; do
    jq -e '.modules | has("com.google.android.gms:play-services-ads:25.5.0") and
        has("com.google.android.ump:user-messaging-platform:4.0.0") and
        ([keys[] | startswith("com.google.android.libraries.ads.mobile.sdk:ads-mobile-sdk:")] | any | not)' "$output/$name.json"
done
