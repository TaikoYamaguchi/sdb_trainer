# U2 Android implementation result

## December 6 implementation checkpoint

Queue job `job_20261206T125459Z_a6bedaef26d6` resumed registry phase 3 and PlaySpec implementation phase 7 on the registered branch. The operator resolved the storage design decision below. The current toolchain spec and plan have independent approvals, and the application checkpoint is `f4edc523783f1abae351aedaa07b76498bfc0c8f`. The product gate remains open. [Specification review](spec-validation.yaml) · [Plan review](plan-validation.yaml)

| Scope | Observed result |
|---|---|
| Package graph | Flutter 3.50.2, Dart 3.14.2. `flutter --version`, `flutter pub get`, `flutter pub get --enforce-lockfile` and `flutter pub outdated` exited 0. Outdated now lists seven constrained transitives plus a newly published file_picker 13.5.0 and six newer delegates. The reviewed editor contract explicitly pins 13.4.1. The 13.5.0 release needs its own native-editor qualification before any latest-version claim. The original archive notice and all 51 local storage source files passed the provenance verifier. |
| Offline application | `flutter test --reporter expanded` passed 40 tests on the supported widget libraries. They include login, cancellation, storage errors, targeted clear, editor submission, image selection, push registration lifetime, and both real calendar placements. `flutter analyze` exited 1. All 2,541 diagnostics matched distinct occurrences on the U1 floor control. The control's SDK and graph differences are documented. Independent current-source acceptance is pending. [Analyzer inputs and replay](evidence/analyzer/README.md) |
| Charts | All 42 product projection cases passed. The 14 captures and the machine-readable observations matched the frozen inputs byte-for-byte after restoring the historical compact-dialog scrim. [Replay](evidence/chart-comparison/tool/verify_product_widgets.py) |
| Storage and updates | On API 30 both original cohorts, the real intermediate 9.2.2→10.0.0 lineage and the updated native client passed their normal same-signer scenarios at `5f5af4d8`. Both fault fixtures passed the disk disagreement, corruption fingerprint and two-engine checks. The intermediate original app's post-read snapshot showed a temporary zero-wrapped-key view. Its later stock read and independent decoder recovered all five synthetic values and the candidate persisted the update across cold restart and logout. The previous failed intermediate attempt remains recorded. The test uses disposable installation lineages. [Both device jobs](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47663860138) |
| Android compile and launch | The independently examined AGP 9.3.3 JDK 17 trial completed both release compilations. The tracked 5f5af4d8 release build also passed with release lint and emitted APK SHA-256 dcbeb3549b774b2f04e87ff508183f52166980ce386dc7b06012b7e8cb69ccc2 and AAB 204c073b6f3f875a7a21001811c63a41f53b54023e827fce9a13c6f13a6ec10e. API 24 booted and passed APK identity checks. The earlier radio driver stopped before application launch. The updated matrix is now pinned in the product and uses active release lint. The minimum-API driver, final SDK classpath and full-application API 30 updates still require their complete results. [Trial review](evidence/agp-patch-review-99260749.md) |
| Support and later phases | API 24 is the minimum. Existing API 23 installations cannot take the update, and their count is unknown. U3 owns iOS/native tooling and U4 owns live OAuth/FCM and device/editor flows. The existing social-provider issuance contract has a separate private owner disposition pending. U9 retains the local storage fork, transitive constraints, support-floor impact, and whole-G3 integration. |

`flutter build apk --release` and `flutter build appbundle --release` execute in the allowlisted Android checkout with synthetic provider configuration. APKs use disposable lab signatures. Real provider calls, production DB/CSV/credentials, store signing, iOS/U4/U9 validation, deployment and merging were outside this job. The local Flutter bundle probe lacked the Android SDK. The native builds and device observations above came from the hosted Android runner.

## Earlier storage decision checkpoint

**Needs human decision on secure storage.** Independent review found that the approved Android configuration of `flutter_secure_storage` 11.2.0 can delete an existing user's encrypted records when Keystore access fails temporarily and then recovers. The latest published release examined on December 6 was 11.2.0. Phase 7 of the existing `mono-spec` task remains open. There is no Draft PR or partial G3-Android approval.

Issue #7 uses branch `agent/issue-7-supero-u2`, task `supero-stack-upgrade-u2`, run `run_supero_stack_upgrade_ee6e6869`, run item `item_run_supero_stack_upgrade_ee6e6869_phase_3` and queue job `job_20261206T120006Z_a3f05013424a`. U0 PR #16 and U1 PR #17 merged. The candidate descends from U1 merge `b1f1add7ec9d9ba1fe2ed5b77975696b34427f3f`. Both outer source hashes match the issue pins.

## Storage decision

The preceding application source locks storage 10.0.0 and uses its default Android cipher and namespace. A healthy store with matching markers can reopen normally under 11.2.0. The native retry path can also remove originals after a transient error while the backup contains no records, and can report success. The approved `resetOnError: false` setting protects a different path. In a genuine algorithm migration, individual unreadable records can also be skipped before cleanup. These are findings from published source. No customer data or destructive experiment was used. [Independent native review](evidence/secure-storage-review.md)

The operator needs either a corrected published dependency or a reviewed amendment to the storage migration design. The amendment must preserve existing records during failed opens, define recovery for older cipher states, and establish retry safety on a disconnected same-signer device. Repository history includes a second source marked 1.5.9+121 whose lock selected 9.2.2. Installed cohorts are unknown. Disabling automatic migration is a proposal with unresolved fresh-install, legacy, pending-recovery and process-restart cases. [Configuration review](evidence/secure-storage-containment-review.md)

## Retained implementation evidence

| Work | Evidence and disposition |
|---|---|
| OSS chart comparison | Revision `18182aa89a3684c283f30ad27e8e46529b45de59` exercised four placements with the frozen first-party inputs and actual chart selection provider. The reviewer independently passed 42 comparison tests and five additional checks. All 22 manifest entries matched, including 14 images. The adapter SHA-256 is `2077fdaeb22a648248cd87b9eca27840f3405e8e2fbe2c22c0fb5cdb32bd7386`. The comparison uses synthetic data and OSS output. [Independent chart review](evidence/chart-review-final.md) |
| Support floor | The operator selected minSdk 24. API 23 installations can keep their installed app and cannot install this update. Affected population is unknown. Carry this impact into the eventual PR and U9. Hosted AOSP API 24 and API 30 boots were verified. [Independent Android entry review](evidence/android-entry-review.md) |
| Prior app | Source `b1f1add7ec9d9ba1fe2ed5b77975696b34427f3f`, Flutter tree `129248e528cf65e4872217c70f43d1a9a1ad9390`, app ID `com.tk_lck.supero`, version 1.5.9+121, storage 10.0.0 and local notifications 21.0.0. The lab variant extracts original account/restore/workout/provider/theme/channel callers, records compile adaptations, and supplies a loopback-only synthetic account and workout receiver. Both native notification channel IDs are exercised on API 30. [Rehearsal source](evidence/android-rehearsal/prepare_prior.py) |
| Partial product candidate | Commit `718275b553c90a7e7533e8efa62cd5b0eff3cb45` preserves the SDK/lock, Gradle chain and both verified wrapper JARs, four chart consumers, partial Google/notification/store adapters and six offline tests. It is incomplete. The editor, session cleanup, synthetic production-entry fixture, native classpath cleanup, release compilation and update checks remain outstanding. |
| Rollback | Forward revert `d7c9a63e2882a84b60fb58402b9cd1ec88cae74d` restored the SDK, dependencies, Android configuration and Dart adapters together, preserving the partial candidate in history. The resulting tracked Flutter tree is exactly the U1 baseline `129248e528cf65e4872217c70f43d1a9a1ad9390`. The untracked local lab fixture is excluded from Git. |

## API 30 rehearsal

The first hosted release built and launched, then failed at `ic_stat_supero` during seed because the release shrinker discarded the dynamically referenced drawable. Commit `0b3aa8df93791b80ac2421acd661ee90a2d41983` retained the icon. The rerun built and installed the old laboratory APK in a loopback-only network namespace. It passed seed and cold restore in separate processes (2278 and 2359). The fixture exercised synthetic account, server-backed nested workout, theme and exercise preferences. Android recorded `high_importance_channel` and `Supero` at importance 5. [First run](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47649067243/job/146080690757) · [Passing run](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47649638169/job/146082481844)

| Passing hosted run artifact | SHA-256 |
|---|---|
| Prior release APK | `6b32cd8c5e6dde5df45c24fc148b034b62011ae7953a3a9eb722672126c3555f` |
| Disposable signer certificate | `c4b847382c171df08f795563bc350936a618dfd17120a338b69b13176085dbac` |
| Prior lab lock | `70e4de89c2f755a233d02e2274b334fa1124e00d638757fb351592fe6ac1ecc7` |
| Prior inputs inventory | `503781d3da019882a20ac46970c9faab18489fe59f222fa3de58e7095acf8877` |

The runner measured these hashes and discarded the APK and signer at job exit. A future paired rehearsal must build both APKs in one job with a new disposable signer and increasing version codes, compare certificate fingerprints, and install the candidate over the seeded data. Channel settings chosen by a user and candidate logout, fault and retry remain unverified.

## Commands and outcomes

| Scope | Commands and results |
|---|---|
| PlaySpec and Git | `git fetch origin master`, `git merge-base --is-ancestor`, `playspec use supero-stack-upgrade-u2`, `playspec prompt --no-copy`, `playspec status`, `shasum -a 256`, `git diff --check` and `git check-ignore .playspec/` confirmed the selected task, artifacts and branch. No phase completion was submitted. |
| Flutter application candidate | `flutter --version`, `flutter pub get`, `flutter pub get --enforce-lockfile` and `flutter pub outdated --json` succeeded with Flutter 3.50.2 / Dart 3.14.2. The resolved graph contains 239 packages and seven transitive version gaps. SHA-256 of the manifest and lock are `fa000125cd8477bfc1257961e9b6bde93db01efa00cbf4a058dce6d271d64d28` and `28a64df783b0f9eeb9d2890b40dc702b00d34375ff41f3b4c2ecec851366cb9c`. |
| Application checks | `flutter analyze --no-pub` exited 1. The initial run had 39 errors in 2,888 diagnostics. At the partial checkpoint 20 errors remained in the legacy editor, with 2,849 total diagnostics. `flutter test --no-pub --reporter expanded` exited 0 with six Google sign-in, notification startup and store-link tests. Session clear, actual editor behavior, and update safety lack passing coverage. |
| Scratch OSS chart | `flutter pub get --offline --enforce-lockfile` and `flutter test --no-pub --reporter expanded test/comparison_test.dart` passed at the final chart revision. `shasum -a 256 -c SHA256SUMS` matched before and after the independent replay. Earlier failed cases are retained in the initial and second chart reviews. |
| Prior lab build | `flutter create --platforms=android --org com.tk_lck --project-name supero --no-pub`, the allowlisted source projection, `flutter pub get --enforce-lockfile` and `flutter build apk --release --target-platform=android-x64 --build-number=121 --no-pub` produced a prior APK. The local prior-only `flutter analyze --no-pub --no-fatal-infos --no-fatal-warnings lib` exited 0 with nine diagnostics. Hosted `apksigner verify --print-certs` and `sha256sum` recorded the disposable identity and bytes before installation. |
| Skipped | Actual candidate `flutter build apk --release`, `flutter build appbundle --release`, release dependency/manifest/DEX inspection, API 24 candidate launch and API 30 installation over the prior app, interruption/retry, logout/retention and subsequent cold start. The known storage loss path and incomplete editor prevent qualification. No iOS, server/DB, real provider, store or deployment checks were run. |

## Independent gate records

| Gate | Exact reviewed revision | Artifact SHA-256 and outcome |
|---|---|---|
| Technical specification, /root/u2_spec_review | 192403d82e658c7be7a79b875aea32fb26e66133 | Spec a02a4f1b6989ac892d590b88b544dc7c952263cacc19fb905bab2ed033b5a1f9, report c577aba511d419ee87a211247ec6a66bf0942f4c11075ecf59d91a2815a9111d. Approved 98/100 after revision. |
| Implementation plan, /root/u2_plan_review | 79312dc63e0a7fee57c31a1cb8928eebe87d3bf0 | Plan f8e086dfa92b6e8447a0cbf199c9a072640ee7632f2051080a3c7133a31f5965, report 65fd8a9170a9a5f468299b4561c1a4a398ad21b97c69d2176504c7287bc54d05. Approved 99/100 after revision. |
| OSS chart comparison, /root/u2_chart_gate_review | 18182aa89a3684c283f30ad27e8e46529b45de59 | Report `9d4b9670f544f7befccb8f4b6df8a6a9c9dcac9f968f1988110d9c7f85b578ba`. Approved for scratch-to-app integration, 100/100. |
| Candidate graph, six plugin tests and adapter identity, /root/u2_chart_gate_review | 718275b553c90a7e7533e8efa62cd5b0eff3cb45 | [Report](evidence/plugin-checkpoint-review.md) `21859f26af25841a577995ad7936c6e2fb8d92f680c16d13c1bb174f22941149`. Verified those three claims, 100/100. |
| Android storage contract, /root/u2_android_entry_review | b59b27044bf09ca67694fb4349cd64205cdcba05 and published native source hashes in report | [Report](evidence/secure-storage-review.md) `8b4c39cb43f88208588a5722e4fd41f8604f6358d7b9fd31e208c6b149ebf0b7`. BLOCKED, 45/100. |
| Alternative storage configuration, /root/u2_android_entry_review | 0b3aa8df93791b80ac2421acd661ee90a2d41983 and the reviewed public 11.2.0 bytes | [Report](evidence/secure-storage-containment-review.md) `0c3a2a61ad5d26f229a9976bb5767209c70036b9668b8e67d3f7707633e3405b`. Candidate for a revised plan only, 65/100. |
| Prior app on isolated Android API 30, /root/u2_android_entry_review | 0b3aa8df93791b80ac2421acd661ee90a2d41983 | [Report](evidence/prior-device-review.md) `3a46a0a4492bbc735f24c463c0a169f1d50ccce081671bc81152b5ef3e1637c0`. Prior build, seed and cold restore passed, 97/100. |
