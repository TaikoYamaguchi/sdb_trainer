# Nine transitive updates on Flutter 3.50.3

**Release qualification withheld.** The [approved amendment](plan.md) and [separate Step 5 review](plan-review.md) cover the jump from [1ac8f748](https://github.com/TaikoYamaguchi/sdb_trainer/commit/1ac8f7484a71af735524fc816364a077aae00c04) to [c54d9ce4](https://github.com/TaikoYamaguchi/sdb_trainer/commit/c54d9ce46977b4030ebd159972d1765a2027b199). The only application change is flutter/pubspec.lock. The paired Gradle collector now compares both adjacent builds on Flutter 3.50.3 and retains the historical Guava control on 3.50.2. Both iOS lock assertions select the new hash. The forward repair workflow now also runs on lock changes.

| Package | Previous | Selected |
|---|---|---|
| google_sign_in_ios | 6.4.0 | 6.4.1 |
| http_parser | 4.1.2 | 4.1.3 |
| permission_handler_windows | 0.2.6 | 0.2.8 |
| sqflite | 2.4.6 | 2.4.7 |
| sqflite_android | 2.4.6 | 2.4.7 |
| sqflite_common | 2.5.17 | 2.5.18+1 |
| sqflite_platform_interface | 2.4.4 | 2.4.4+1 |
| synchronized | 3.6.1+1 | 3.6.1+3 |
| uuid | 4.6.0 | 4.7.0 |

The solver reproduced the trial lock without changing direct dependencies, the storage fork, platform floors or graph edges among the 239 packages. The +1 patch supersedes the December 12 sqflite_common proposal and recognizes both SQL transaction-end spellings. [Independent graph, advisories and HTTP backout review](graph-wire-review.md) · [Raw graph and wire records](graph-wire.tar.gz) · [Index](graph-wire-members.json)

## Outstanding resolution work

The [current outdated inventory](trial.json) matches the product run in graph-wire.tar.gz. Selection of another package family needs its own scope and review.

- Nine further upgradable entries remain. They are android_file_picker, file_picker_darwin, file_picker_web, firebase_auth_platform_interface, firebase_auth_web, firebase_core_web, flutter_local_notifications_web, flutter_local_notifications_windows and vector_graphics_compiler.
- Eight further resolutions require repinning file_picker, firebase_analytics, firebase_auth, firebase_core, firebase_messaging, firebase_messaging_platform_interface, flutter_local_notifications and material_ui.
- The seven [constraints](control-review.md) remain on animated_checkmark, cross_file, material_color_utilities, pointycastle, test_api, widget_event and xml. No override was used.
- Backend and service snapshots retain their tested versions and dated findings. The owner-selected admin tuple remains the engineering baseline. A newer registry listing confers no compatibility, G1 or G7 approval.

## Commands, controls and recovery

[Independent caller validation](local-review.md) reconciles 653 candidate executions, the added plugin replay and the revised parser control.

Commands ran in the registered worktree or the indicated synthetic projections under PJ/scratch/u9-transitive-product-4ce02548192c. The archives retain the original drivers and stdout/stderr or their digests. Paths in the drivers refer to that execution workspace. Use fresh disposable output directories for another run.

1. Ran `python3 -B solver.py 1ac8f7484a71af735524fc816364a077aae00c04` for U3 projection, `flutter pub get --offline --enforce-lockfile` before and after the [named upgrade](plan.md), then `flutter pub outdated --json`, `python3 -B osv.py` and `python3 -B freeze.py c54d9ce46977b4030ebd159972d1765a2027b199`. The freeze wrapper invokes `python3 -B scripts/u9_freeze.py` in an allowlisted input directory.
2. Ran `python3 -B measure.py <control|candidate> <exact-revision>` for both revisions above. Each used `flutter pub get --offline --enforce-lockfile`, restored the tracked lint file, then ran `flutter analyze --no-pub` and `flutter test --no-pub --machine`. Both had identical 231 infos and exit 1, 61 original passes and zero skips. Tracked lint, manifest and lock hashes are recorded around both commands.
3. Ran `bash regressions.sh <projection>`, `python3 -B path-ads.py`, `python3 -B contract.py <product>`, then `python3 -B project.py <group> <revision>` and `python3 -B <group>.py <group>` for compat, route and overlap on both graphs. The renamed public interface negative returned 254 as expected. Original public invocation and forwarding caller checks passed. [Local drivers, projected inputs and raw test results](local.tar.gz) · [Index](local-members.json)
4. Ran `flutter test --no-pub --machine test/boundaries_test.dart` and `flutter test --no-pub --machine --dart-define=SCENARIO=<current|session|disposed> test/share_cache_test.dart` on both graphs. All five candidate boundary tests passed. On the previous graph the +50 year case returned 1976 instead of 2076. This negative control is separate from the original suite. The iOS host uses synthetic accounts. The real FeedCard menu callback used two real temporary files with synthetic database metadata and a capturing share platform. The first fixture used an unsupported factory, then a fake-clock completer timed out. The corrected fixture uses the plugin factory interface and awaits the actual callback across invalidation. Both graphs passed the three scenarios. SQLite storage is tested separately in the guest.
5. Ran `python3 -B prepare-current-client.py <wire-client> <Dart 3.14.3 binary>`, `python3 -B project.py <product> <wire-projection>` from the server projection driver, and `python3 -B wire.py <wire-projection> <scratch-root> <product>`. The real CBC, GCM and current HTTP clients ran after both preconnection suites on fresh, guarded PG12 and PG19 projects. The driver applied the image fence and rechecked accepted data after a return to the prior image.
6. For the complete product inverse, used an isolated GIT_INDEX_FILE with `git read-tree c54d9ce4`, `git diff --binary 1ac8f748 c54d9ce4`, `git apply --cached -R <patch>` and `git write-tree`. This matched the exact predecessor used for the clean control checks. The synthetic cache binary recovery does not authorize a store downgrade.
7. Ran `python3 -B scripts/u6_rehearsal.py negative`, `python3 -B scripts/u8_rehearsal.py negative`, `python3 -B scripts/tests/test_u9_gate.py` and `python3 -B scripts/u9_gate.py`. The 64 and 12 preconnection checks and eleven checker tests passed. [Hosted qualification](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49678186158) agrees with the local failure. Inputs changed, independent full qualification remains pending, G1/all-latest and G3/analyzer fail and thirteen groups remain blocked.

No physical-device, signed iOS, authorized Google/Kakao/FCM, representative staging or production-like operational recovery commands ran in this batch. Actual device UI and identity journeys, provider effects, signed archive, representative DB size/extensions/grants, approved RPO/RTO/write pause, service backout, advisory disposition, matched staging performance and the auxiliary contract or explicit exclusion still need evidence. No production or store action, merge, external provider send, real CSV or notebook execution occurred.

## Hosted builds and rollback

[Independent hosted review and native archives](native-review.md) · [Android SQLite recovery](sqlite-review.md) · [All five guest runs](guest.json)

- The [Android release workflow](../../../../../.github/workflows/supero-u2-product.yml) ran `flutter test --no-pub --reporter expanded`, `flutter build apk --release --no-pub --build-number 122` and `flutter build appbundle --release --no-pub --build-number 122`. API 24 first launch, cold launch and typed cancellation passed. Both [normal API 30 updates](../../../../../.github/workflows/supero-u2-update.yml) and both [forward repairs](../../../../../.github/workflows/supero-u9-forward-fix.yml) passed. Forward CBC required a retry after HTTP 429. The linked workflows preserve exact Gradle commands, emulator invocations and both cohort definitions.
- The [iOS workflow](../../../../../.github/workflows/supero-u3-ios.yml) ran the expanded suite, `flutter build ios --simulator --verbose` and `flutter build ios --release --no-codesign --verbose`. The simulator and unsigned device builds passed. Two High nanopb advisories still require disposition.
- The [SQLite workflow](../../../../../.github/workflows/supero-u9-cache.yml) ran `bash "$probe/cache_build.sh"` and `API=30 U2_DEVICE_TEST=product bash docs/features/supero-stack-upgrade-u2/evidence/android-rehearsal/boot_guest.sh`. The [build](cache_build.sh) and [guest commands](cache_device.sh) use release-mode test entry points. After two signer extraction failures and two rejected certificate mismatches, run 49683577964 verified migration, edit, rollback and cold reopen. The author ran `python3 -B cache-jobs.py` and `python3 -B check-guest.py` against the Actions records. The four earlier attempts supply no device passes.
- The product at c54d9ce4 and the successful SQLite runner at dd0f4901 share the identical Flutter and third_party trees. To back out this batch, revert its workflow and lock changes together to 1ac8f748, enforce the previous lock and repeat the control checks. The isolated Git inverse and synthetic same-version APK reinstall establish source and cache recovery only. Field recovery still needs its own evidence.
