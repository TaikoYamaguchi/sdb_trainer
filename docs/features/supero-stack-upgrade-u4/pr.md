Fixes #9

## Summary

- Verified sign-in publishes the active account before workout timer recovery. Session expiry hides protected controls while the app checks the captured account. Notification opt-out and logout clean up the registration owned by that account.
- Feed and media changes keep pending edits tied to their original account and route. After an acknowledged feed save, a failed refresh can retry the reads without submitting the edit again.
- The frozen app at `52656cef94607db3ada629ba80b375451135558d` passed the synthetic regressions and both hosted builds. The owner accepted that evidence for U4 branch integration and assigned live qualification to U9. [Progression decision](https://github.com/TaikoYamaguchi/sdb_trainer/blob/621c45864d47831e542ef74ef7e917f7ffafce22/docs/features/supero-stack-upgrade/u4-progression-decision.md)

## Why this PR

U2 and U3 established that the upgraded plugins compiled. U4 addresses what happens when a user acts twice, leaves a route, signs out or loses a response after the server has already saved a change. The regression fixtures exercise those paths through app callbacks, storage, providers and the visible state.

## Changed files and behavior

| Files | User-visible behavior |
| --- | --- |
| `main.dart`, `pages/login/login.dart`, `src/widgets/active_session_guard.dart`, `src/utils/{account_session,provider_sessions,firebase_fcm,push_registration}.dart` under `flutter/lib` | Provider handoffs are serialized. Refusal or expiry rechecks the original session. Notification registration, presentation and taps use the current ownership record. |
| Feed, profile and exercise pages, `src/utils/feedCard.dart`, `providers/`, `repository/` and `flutter/assets/editor/editor.js` | Likes and comments wait for acknowledgements, canceled media operations discard late results, and an ambiguous feed edit holds repeat submissions for manual inspection. |
| `flutter/lib/providers/routinetime.dart` and workout/share controls | A second start joins the pending operation. A failed native display leaves the restored workout running. A failed native cancellation leaves a persisted cleanup request. |
| `flutter/test/`, the U2/U3 hosted workflows, `prepare_ios.py` and U4 evidence | Regression fixtures cover failure and recovery. Synthetic Android and iOS builds use test service inputs. [Implementation record and coverage matrix](https://github.com/TaikoYamaguchi/sdb_trainer/blob/8036bd72a8d9463007268cdbb1785d493674a6d7/docs/features/supero-stack-upgrade-u4/result.md) |

## Tests run

| Environment | Command and outcome |
| --- | --- |
| Fresh loopback-only projection | `flutter pub get --offline --enforce-lockfile` exited 0. `flutter test --no-pub --reporter expanded` passed 57/57. A separate serial run passed 4/4 archived Apple/Firebase, Kakao and permission fixtures. [Commands and output](https://github.com/TaikoYamaguchi/sdb_trainer/blob/23352dc66e94e373c533f536d5963f92183bd2e8/docs/features/supero-stack-upgrade-u4/evidence/replay-20261207.txt) |
| Default analyzer | `flutter analyze --no-pub` exited **1** with 26 warnings, 2,474 infos and zero errors. Compared with U3, there were zero new diagnostics and 41 fewer infos. |
| Hosted Android, frozen SHA | 57/57 passed. `flutter build apk --release --no-pub --build-number 122`, `flutter build appbundle --release --no-pub --build-number 122` and `:app:lintVitalRelease` passed. Bundle checks, API 24 startup and a synthetic Kakao cancellation passed. [Android job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47702967803/job/146250985657) |
| Hosted iOS, frozen SHA | 57/57 passed. `pod install --deployment`, `flutter build ios --simulator --verbose`, `flutter build ios --release --no-codesign --verbose` and both native inspections passed. [iOS job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47702967797/job/146250985625) |
| Repository | `git diff --check origin/master...HEAD` and `shasum -a 256 -c evidence/review-sha256.txt` (from the U4 documents directory) passed. Backend/DB and npm/pnpm commands were skipped for this Flutter scope. |

## Risk notes and follow-up

- U9 needs physical Android/iOS journeys, a same-signer update and Keychain check, authorized live OAuth and FCM/APNs delivery, native media and external sheets. The existing server identity-assurance decision, default analyzer outcome and Firebase Admin 7.8.0 / HTTPX 0.28.1 compatibility exception remain open.
- The U4 decision permits integrating the frozen app with two open items. An uncertain feed edit blocks repeat submissions and requires manual inspection. U9 must resolve automatic comparison of the draft with the saved text and attachments, or record an explicit final decision. Same-session timer display retry through the visible sign-in flow also needs verification. [Qualification details](https://github.com/TaikoYamaguchi/sdb_trainer/blob/0eb56e5db9a8d099af933c8192df67371f800c41/docs/features/supero-stack-upgrade-u4/result.md#u4-feed-and-timer-qualification) · [U9 tracking](https://github.com/TaikoYamaguchi/sdb_trainer/issues/14#issuecomment-7466455100)
- The operator owns final independent PR review and merge authorization. U5 follows the actual U4 merge.

**PlaySpec task** `supero-stack-upgrade-u4` · `mono-spec` · registry phase 5. [Implementation review](https://github.com/TaikoYamaguchi/sdb_trainer/issues/9#issuecomment-7466397658) · [Focused-test review](https://github.com/TaikoYamaguchi/sdb_trainer/issues/9#issuecomment-7466453146) · [Refactor review](https://github.com/TaikoYamaguchi/sdb_trainer/issues/9#issuecomment-7466480641)
