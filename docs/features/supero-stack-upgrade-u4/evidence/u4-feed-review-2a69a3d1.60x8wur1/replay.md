# Replay the saved-feed refresh checks

These two widget tests exercise the production feed editor at product commit `2a69a3d1c2eeb866735d2f03ca08a368ab003e0d`. One covers a successful save and readback. The other makes the first personal-history read fail, invokes the retry action, and checks that only reads follow the original write.

From a checkout containing this evidence, use Flutter 3.50.2 at revision `7ba05ddf9b7af365a5d690bd7c42718d74a17a75`, with the frozen packages already in the pub cache. The commands create a temporary synthetic application. The test clients record the requests in memory.

```sh
repo=$(git rev-parse --show-toplevel)
product=2a69a3d1c2eeb866735d2f03ca08a368ab003e0d
evidence="$repo/docs/features/supero-stack-upgrade-u4/evidence/u4-feed-review-2a69a3d1.60x8wur1"
run_dir=$(mktemp -d)
git clone --quiet --local --no-checkout "$repo" "$run_dir/work"
git -C "$repo" show "$product:docs/features/supero-stack-upgrade-u3/evidence/prepare_ios.py" > "$run_dir/prepare.py"
(cd "$run_dir/work" && python3 "$run_dir/prepare.py" "$product")
cp "$evidence/work/flutter/test/independent_feed_success_test.dart" "$run_dir/work/flutter/test/"
cp "$evidence/work/flutter/test/independent_feed_refresh_retry_test.dart" "$run_dir/work/flutter/test/"
(
  cd "$run_dir/work/flutter" &&
  flutter pub get --offline --enforce-lockfile &&
  flutter test --no-pub --reporter expanded --concurrency=1 \
    test/independent_feed_success_test.dart test/independent_feed_refresh_retry_test.dart
)
```

A successful run passes both tests and writes `successful-feed-requests.json` and `feed-requests.json` in `$run_dir`. Compare the HTTP methods and request counts with the [checkpoint](checkpoint.md). The preserved [Dart fixtures](work/flutter/test/) and [program form receiver](loopback_replay.py) retain their original bytes and paths from [digests.txt](digests.txt). Other fixtures in that inventory exercise earlier failure cases and have their own expected outcomes.
