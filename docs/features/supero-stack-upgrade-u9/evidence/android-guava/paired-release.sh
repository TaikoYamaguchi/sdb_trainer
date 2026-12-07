#!/usr/bin/env bash
# Run after the synthetic product build in the disposable Android CI runner.
set -euo pipefail
: "${RUNNER_TEMP:?}" "${GITHUB_SHA:?}"
control=db32ba0ec848743e82e9f6db6f63e92edfc235b1
product="$RUNNER_TEMP/product-checkout"
lab=docs/features/supero-stack-upgrade-u2/evidence/android-rehearsal
feature=docs/features/supero-stack-upgrade-u9
output="$RUNNER_TEMP/paired-release"
mkdir "$output"
cd "$product"
git fetch --no-tags --depth=1 --filter=blob:none origin "$control"
git show "$GITHUB_SHA:$feature/evidence/android-guava/inventory.init.gradle" > "$output/inventory.init.gradle"
git show "$control:$feature/evidence/native/maven-3bef523e.json" > "$output/historical.json"

# Build a second allowlisted source projection, with its own .gradle and Flutter project state.
control_project="$RUNNER_TEMP/u9-control/product-checkout"
mkdir -p "$control_project"
git -C "$control_project" init -q
git -C "$control_project" remote add origin https://github.com/TaikoYamaguchi/sdb_trainer.git
git -C "$control_project" fetch --no-tags --depth=1 --filter=blob:none origin "$control"
(
    cd "$control_project"
    git restore --source="$control" --worktree -- "$lab/prepare_product.py" "$lab/product_cancel.dart" "$lab/ProductCancelActivity.kt"
    python3 "$lab/prepare_product.py" "$control"
    cd flutter
    flutter pub get --enforce-lockfile
    cp "$product/flutter/android/local.properties" android/local.properties
)
for side in control candidate; do
    project="$product"
    [[ "$side" != control ]] || project="$control_project"
    cd "$project/flutter"
    gradle=(android/gradlew -p android --console=plain --no-configuration-cache)
    retry="$product/$lab/gradle_retry.sh"
    bash "$retry" "${gradle[@]}" --init-script "$output/inventory.init.gradle" ":app:u9ReleaseInventory" "-Pu9Output=$output/$side.json"
    bash "$retry" "${gradle[@]}" :app:dependencyInsight --configuration releaseRuntimeClasspath --dependency com.google.guava:guava > "$output/$side-guava.txt"
    bash "$retry" "${gradle[@]}" :app:dependencies --configuration releaseRuntimeClasspath > "$output/$side-tree.txt"
done
jq -e '(.maven | length) == 178 and ([.maven[].gav] | unique | length) == 178' "$output/historical.json"
diff -u <(jq -r '.maven[].gav' "$output/historical.json" | sort) <(jq -r '.modules | keys[]' "$output/control.json" | sort)
jq -e -s '.[0].attributes == .[1].attributes' "$output/control.json" "$output/candidate.json"
jq -e '.modules["com.google.guava:guava:31.1-android"].files | map(.sha256) == ["32ac2ed709d96d278b5d2e3e5cea178fa4939939c525fb647532f013308db309"]' "$output/control.json"
jq -e '.modules["com.google.guava:guava:33.8.0-android"].files | map(.sha256) == ["c88b3bd93382316b00a387b629d2cc2620119e16c46554b07fa14e9aa07f990e"]' "$output/candidate.json"
