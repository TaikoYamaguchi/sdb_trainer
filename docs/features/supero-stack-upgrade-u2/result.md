# U2 implementation entry

Issue #7 is blocked before product implementation. The reviewed plan and isolated experiments are available on the issue branch. The owner’s v4 entry condition requires either applicable Syncfusion Charts/Core rights or independently demonstrated chart equivalence. The compatible OSS graph and the five gesture tests cover part of that condition.

## Open decisions and evidence

| Condition | Verified in this job | Smallest next input or action |
|---|---|---|
| Chart eligibility | Current app locks Charts/Core 32.2.9. Proposed 35.2.15 rights are unverified. The OSS graph uses fl_chart 1.3.2 with no Syncfusion packages. Two missing gestures of the plain widget were reproduced, and the gesture adapter passed five isolated tests. The app’s actual date-axis/legend behavior, zoom limit at 0.7 and exercise-detail selection across its real screens still lack a comparative result. No prior chart test or reference capture was found in tracked app sources or available git history. | Supply an existing authorized reference for those interactions or an applicable rights reference. Use a permitted reference to finish the screen-level OSS comparison, with independent verification of the revised candidate. No credentials or license keys belong in an issue. |
| API 23 support | app/build.gradle sets minSdk 23. The official Flutter 3.50 matrix supports Android API 24–37. The proposed SDK excludes API 23 from future updates. The repository supplies no active-install count or prior decision for that population. | Provide aggregate support-impact evidence or the owner’s disposition for the affected installations. |
| In-place update | Releases list was empty and GitHub Actions reported zero artifacts. No prior APK was found in the relevant worktrees or PJ/scratch. Several source revisions share 1.5.9+121. This runner had no registered Java runtime, and adb/sdkmanager/emulator were absent from the job PATH. No authorized prior test signer/fixture or disposable update target was identified. | Identify an approved prior test APK or its exact rebuildable source/configuration. A pair built with the same disposable test signer can be used with an isolated device/emulator. Validate retained session/workout data and channel settings by updating in place. Source history alone establishes no tested release lineage. |

The predecessor merges were verified against GitHub. U0 PR #16 merged at 0568da14 and U1 PR #17 at the required base b1f1add7ec9d9ba1fe2ed5b77975696b34427f3f. The phase-plan and total-spec digests match the operator packet. The existing mono-spec task is supero-stack-upgrade-u2. The registry identity is run_supero_stack_upgrade_ee6e6869 / item_run_supero_stack_upgrade_ee6e6869_phase_3 / job_20261206T113040Z_ad395470a91f.

## Verification commands

| Context | Commands | Observed result |
|---|---|---|
| Toolchain | `flutter --version` | Exit 0. Flutter 3.50.2 at 7ba05ddf9b7af365a5d690bd7c42718d74a17a75, Dart 3.14.2. The release catalog points at the same stable revision. |
| Scratch full candidate manifest, OSS substitution | `flutter pub get`, `flutter pub get --enforce-lockfile`, `flutter pub outdated --json` | Exit 0 for all three, independently replayed. 239 packages, seven transitive differences and zero Syncfusion archives in the fresh resolver cache. Lock SHA-256 081967cb813291582be82dd9f286803787df61e879e6a76e3d6d2442ee82d057. |
| Scratch OSS-only widget package | `flutter pub get` (author) and `flutter pub get --enforce-lockfile` (independent). Run `flutter test --no-pub --reporter expanded` on the unadapted fixture alone, or select `test/chart_probe_test.dart` in the two-fixture reproduction. | Exit 0 for resolution, exit 1 for the unadapted probe. Touch index and pinch passed; double tap and selection rectangle both stayed at scale 1.0. The independent reviewer reproduced the 2/4 result. |
| Same scratch package with composed gesture handlers | `flutter test --no-pub --reporter expanded test/adapted_gestures_test.dart` | Final author and independent runs exited 0, five passing. See plan.md for the first failed post-zoom tap and its corrected expected position. The test uses a synthetic 2.5 scale cap. |
| Repository and artifact integrity | `git diff --check`, `git diff --cached --check`, `shasum -a 256`, `git merge-base --is-ancestor`, `git check-ignore .playspec/` | Checked issue-branch ancestry, raw sources/review targets, whitespace and local-only PlaySpec state. |
| Actual Flutter app | `flutter pub get`, `flutter pub get --enforce-lockfile`, `flutter pub outdated`, `flutter analyze`, `flutter test`, `flutter build apk --release`, `flutter build appbundle --release` | NOT RUN. Product implementation is gated. Resolving the unchanged app manifest would use the commercial graph. APK/AAB and the in-place update have no pass evidence. |
| Other suites | Backend/DB, iOS and online OAuth/FCM | Outside U2 partial G3-Android. The scripts npm lock has an empty packages map and no relevant app validation script. |

Only U2 documentation, independent review reports and scratch-test evidence differ from the merged base. The product manifest, lock, Dart application and Gradle files match master. U2 partial G3-Android remains open. Resume on the same issue branch and task after addressing the recorded conditions.

## Independent gate records

| Gate | Exact reviewed revision | Artifact SHA-256 and outcome |
|---|---|---|
| Technical specification, /root/u2_spec_review | 192403d82e658c7be7a79b875aea32fb26e66133 | Spec a02a4f1b6989ac892d590b88b544dc7c952263cacc19fb905bab2ed033b5a1f9, report c577aba511d419ee87a211247ec6a66bf0942f4c11075ecf59d91a2815a9111d. Approved 98/100 after revision. |
| Implementation plan, /root/u2_plan_review | 79312dc63e0a7fee57c31a1cb8928eebe87d3bf0 | Plan f8e086dfa92b6e8447a0cbf199c9a072640ee7632f2051080a3c7133a31f5965, report 65fd8a9170a9a5f468299b4561c1a4a398ad21b97c69d2176504c7287bc54d05. Approved 99/100 after revision. |

PlaySpec has entered phase 7 (implementation). It is pending at entry with no product changes. The reviewers assessed the spec, plan and scratch evidence. The actual app has no release-build or device verification record for this candidate.
