Fixes #7

## Summary

Updates the Flutter Android application to Flutter 3.50.2 / Dart 3.14.2, AGP 9.3.3, Gradle 9.5.0 and JDK 17. The Android package continues to use com.tk_lck.supero. The release compiles against API 37, targets API 36 and supports API 24 and later.

The application adapts the login, notifications and editor plugins, preserves the chart interactions using fl_chart, and makes account restoration and sign-out use the durable storage transaction. The Android storage implementation is the identified local fork 11.2.0+supero.1. The inventory records the upstream archive digest. The Android pre-build verifier checks all 51 vendored files. WorkManager's generated Room constructor is retained in release builds.

## Changed files

- flutter/.flutter-version, flutter/pubspec.yaml, flutter/pubspec.lock and flutter/android contain the SDK pin, package graph, native configuration, app activity, both wrappers and release retention rules.
- flutter/lib, flutter/assets and flutter/test contain the application adapters, chart and local editor, and offline regression suite.
- third_party/flutter_secure_storage and flutter/tool contain the reviewed local dependency and its provenance verifier.
- docs/features/supero-stack-upgrade-u2 and .github/workflows/supero-u2-*.yml contain the specifications, independent reviews and isolated Android fixtures.

## Tests run

- `flutter --version`, `flutter pub get`, `flutter pub get --offline --enforce-lockfile` and `flutter pub outdated` exited 0. Both ordinary and synthetic release projections passed all 43 tests with `flutter test --no-pub --reporter expanded`. The separate chart replay passed 42 cases and reproduced 14 captures and the observations file.
- `flutter analyze` exited 1 with 26 warnings and 2,515 infos. Independent comparison mapped every diagnostic to a distinct baseline occurrence, with no new diagnostics or compile errors. [Analyzer replay](https://github.com/TaikoYamaguchi/sdb_trainer/blob/b1df9f6b41fa9c3f85962b77e873ac7e38d682e8/docs/features/supero-stack-upgrade-u2/evidence/analyzer/README.md)
- `flutter build apk --release --no-pub --build-number 122`, `flutter build appbundle --release --no-pub --build-number 122` and `:app:lintVitalRelease` passed. APK SHA-256 `2ba82f0e72a698bff53c958d5db4d8043b876b2adf3a3ebe6bd0bed8cbf3a9cf`, AAB SHA-256 `02fc264612f33881a89e7999337d2629ae0e7d865b1bb62a600e6ad5ad4ea340`. The signed AAB matched the APK certificate. Its base manifest and a universal APK derived from it verified the SDK values, provider resources and callback bytecode. The isolated API 24 guest displayed the app after two distinct launches, then exercised the native receiver and verified typed cancellation with unchanged account state. [API 24 release and device results](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47676984797/job/146168953186)
- API 30 install-over tests passed with both original storage versions, 9.2.2 and 10.0.0. Same-signer updates retained the saved workout and user notification settings, restored after an outage, stopped the real timer and remained signed out on new processes following logout or expiry. The separate native tests passed chronological migration, corruption, interruption/retry and competing Flutter engine checks. `python3 flutter/tool/verify_storage_source.py` verified all 51 source files. [Paired app updates](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47673999621) · [Native storage](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47663860138)

## PlaySpec task

supero-stack-upgrade-u2 (mono-spec), registry run run_supero_stack_upgrade_ee6e6869, item item_run_supero_stack_upgrade_ee6e6869_phase_3.

## Risk notes

JDK file-based AAB signature verification passed with a streaming-reader layout warning. SDK tooling also reported an XML schema-version warning. API 23 installations can retain the previous app and cannot install this update. Their count is unknown. The laboratory APKs use disposable signers and synthetic accounts. U3 owns iOS, U4 owns live OAuth/FCM and native editor/picker behavior, and U9 owns full G3 and latest-package qualification. U4/U9 retain the separate server-side provider contract and native qualification of file_picker 13.5.0. A power interruption in the original 10.0.0 intermediate app’s transient zero-wrapped-key interval was untested. Restore the app SDK, dependency lock, Android toolchain and coordinated adapter changes together for a source rollback. Existing migrated device data requires an independently verified recovery path.
