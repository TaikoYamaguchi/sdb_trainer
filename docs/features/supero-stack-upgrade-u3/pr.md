Fixes #8

## Summary

- Supero now builds for iPhone and iPad on iOS 15.0 and later with the Flutter 3.50.2 / Dart 3.14.2 graph merged in U2.
- Runner uses the Flutter scene lifecycle for plugin registration and OAuth callbacks, and declares the background notification mode used by the app. Its bundle ID, signing references and entitlement bytes are preserved.
- Clean Pods replay, 43 offline tests, simulator and unsigned device compilation, and native configuration checks passed. Independent review qualified partial G3-iOS. [Hosted job and receipts](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47689819246/job/146209483296)

## Why this PR

The U2 package freeze moved required iOS plugins to a 15.0 minimum. The previous project still contained 12.0 and 13.0 deployment settings, the Podfile forced 13.0 on dependencies, and the lock contained an older Firebase SDK. The previous app-delegate registration also predated the frozen engine’s scene lifecycle.

## Changed files and behavior

- `flutter/ios/Podfile`, `Podfile.lock` and `flutter/pubspec.yaml` select one CocoaPods graph. Flutter plugin podspecs supply the Google SDKs, the obsolete manual Kakao SDK dependencies were removed, and the notification permission macro is applied to its owning target.
- `flutter/ios/Runner.xcodeproj`, its shared Runner scheme and `flutter/ios/Flutter/{Profile.xcconfig,AppFrameworkInfo.plist}` align Debug/Profile/Release and Flutter’s packaged framework floor with iOS 15.0.
- `flutter/ios/Runner/{AppDelegate.swift,Info.plist}` attach the notification delegate and register plugins at implicit-engine initialization. The scene forwards warm Google/Kakao callbacks into the existing plugin and Dart attempt. Supero still guards account activation and protected navigation. Kakao may already have stored its own provider token. The existing Keychain service and account keys continue to serve restore and logout.
- `.github/workflows/supero-u3-ios.yml` and `docs/features/supero-stack-upgrade-u3/` contain the synthetic compile fixture, native inspections, approved documents, independent reviews and raw product receipts. [Implementation record](https://github.com/TaikoYamaguchi/sdb_trainer/blob/e2d28c81a85fafa6c0c823e54f04649de7305e67/docs/features/supero-stack-upgrade-u3/result.md)

## Tests run

- `flutter precache --ios`, `flutter pub get --enforce-lockfile` and the initial clean `pod install --repo-update` succeeded. On a second fresh installation `pod install --deployment` and byte comparisons of the tracked lock and Pods/Manifest.lock passed. The 52 Pods include Firebase/CoreOnly 12.19.3. Podfile.lock SHA-256 is `842f407829a09393d907002358368503ff9ba115dabccdc8f517ecf44bd1bc92`.
- `flutter test --no-pub --reporter expanded` passed 43/43 on the hosted runner and after a fresh local `flutter pub get --offline --enforce-lockfile`. The frozen Dart lock matched in both environments. `ruby -c flutter/ios/Podfile`, native `plutil -lint` and `git diff --check` passed.
- `flutter build ios --simulator --verbose` and `flutter build ios --release --no-codesign --verbose` both exited 0 on Xcode 27.2. The two `verify_ios.py` invocations inspected 44 simulator and 42 device images, all with a 15.0 minimum, and found all 26 plugin classes on each Runner architecture. Both targets passed the asset dependency, packaged resource, configuration and input-drift checks. The simulator covered arm64 and x86_64, the release arm64. [Final evidence archive](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47689819246/artifacts/16005414055)
- Earlier attempts failed on the lab resource path and then on a verifier that read Flutter’s removed source-plist minimum. The corrected run inspected the packaged framework. Independent controls also checked missing/wrong-slice dependencies. Local Xcode was unavailable. Signing, device installation, live OAuth and notification delivery were skipped and remain blocked for U4. [Independent focused-test and scope reviews](https://github.com/TaikoYamaguchi/sdb_trainer/blob/4b1d4fae50b8b59085569d79c841acf052c3fba1/docs/features/supero-stack-upgrade-u3/evidence/product-review.md)

## Risk notes and follow-up

iOS 13–14 installations need an OS upgrade to receive this build. Affected installation counts and historical iOS 12 distribution are unknown. The pinned firebase_core selects native Firebase 12.19.3 through CocoaPods and 13.2.0 through SwiftPM. Several locked Pods now carry deprecation notices. U9 retains the manager and whole-stack version qualification. [Operator support decision](https://github.com/TaikoYamaguchi/sdb_trainer/issues/8#issuecomment-7462218904)

U4 needs an authorized signer, earlier same-signer installation, physical device and sandbox providers to verify archive, update, launch, workout/session retention, canceled or stale OAuth, provider cleanup, logout and Keychain clear after restart, and APNs/FCM delivery and taps. U9 integrates G3/G4. Recovery requires the matched SDK, locks and native project for a source rollback, and a verified forward fix or backup for an upgraded installation.

## PlaySpec task

`supero-stack-upgrade-u3` · `mono-spec` · registry run `run_supero_stack_upgrade_ee6e6869`, item `item_run_supero_stack_upgrade_ee6e6869_phase_4`.
