# Independent timer recovery recheck

**Verdict. Both prior high-severity findings are closed for the exercised paths at `52656cef94607db3ada629ba80b375451135558d`.** The locked suite passed all 57 tests in 23 files with zero skips. No unresolved finding remains in this checkpoint. Reviewer session `/root/u4_spec_validation`. Root Git tree `5142f477bf8f305a27a2dad1642ebf9dc6fc7e7b`, Flutter tree `36bc94edc84a8e19b6867047b81ba0bfc88e14dd`.

1. **Prior high — cancellation refusal blocked login.** The original real email-control fixture again seeded a pending timer cancellation and refused the native cancel. It observed the account exchange and profile requests, one secure session activation, one cancellation attempt, **one protected screen** and a retained pending marker. At `73be7bf3` the same fixture showed zero protected screens. Login now publishes the verified account first, then restores timer state independently (login.dart lines 481–486 and 500–510).
2. **Prior high — native display failure prevented an active workout from restoring.** With index 4 running on disk, a refused first native display and a successful second restore now leave the provider running at index 4 with **two show attempts**. This fixture produced a stopped flag, index −1 and one attempt at `73be7bf3`. The committed regression separately checks ticker object identity across retry. routinetime.dart lines 196–199 and 241–246 preserve the logical timer during presentation recovery.

The earlier independent run on `1078705f548c0eb36edc934186b015eb5e36ccc2` reproduced one failed committed test (56 passed and 1 failed, raw tests.jsonl SHA-256 `8445e8771778a14fadfd90edf6c9dec8969271fdfa6d408f0d608814b3681698`). Its email fixture expected one cancellation and recorded zero at login_success_test.dart line 276. Both independent timer regressions passed on that revision. Git identifies exactly one file changed from that revision to this one, flutter/test/login_success_test.dart. Their entire flutter/lib Git tree is identical, `6a94a3b5c7fb00bbbcbe8e0732ed95f24d4d0756`. At this revision the callback records method and arguments before refusing the call. After Flutter settles, the committed test checks email cancellation method, ID 0, retained stop intent, protected route, and zero Google cancellation calls. Latest committed login fixture raw SHA-256 `2d7ab4b6f2a10f6c1ed85149c480a3b86099a8e28d0049221059423e16dc6f7c`.

Both independent fixtures are byte-identical to the cases that failed at `73be7bf3`. They ran in a serial invocation of `flutter test --no-pub --concurrency=1 --reporter expanded`, exit 0, after the clean committed suite. The full suite used `flutter test --no-pub --machine`, exit 0. Frozen offline resolution exited 0 with unchanged pub lock SHA-256 `b54a0c73d03e1e5dea8918f8f0722db7e87f960b27cfd22cdac663fd224a95ca` on Flutter 3.50.2/Dart 3.14.2.

Default `flutter analyze --no-pub` exited 1 with **0 errors, 26 warnings, 2,474 infos**. The independently captured `ce068573` baseline contained 0 errors, 26 warnings and 2,515 infos. Comparing severity, code, message and file path with multiplicity produced **0 new diagnostics and 41 removed infos**. All 619 selected paths matched the prior offline input set. Compared with `73be7bf3`, only four projected inputs changed. Their raw Git SHA-256 values are in `source.sha256`. Previously established synthetic service inputs, a placeholder Kakao key and test AdMob units were retained. Real provider secrets and platform configurations were outside this run.

| Evidence | Raw SHA-256 |
| --- | --- |
| Target login.dart | `960e6600272e751ba2ba79e213b43a16c35427657246bd382a57bb715fcf9597` |
| Target routinetime.dart | `3f96715aa85f30a3970e3e2ba4d4dbe2d250395cfaf9941a70f7bfaeae7265b8` |
| source.sha256 | `c179089ce7d0b980b57b9c184d47491abfab91ac3bcfa17744e7e8c5297f22d5` |
| projection-hashes.json | `0b0eb4ac029b9ea3250bed5d537d6e87d4fe0ec621958574e16f26642e087e28` |
| test-inventory.json | `c21d8cec74cb90b010a424a0ebe89d33a1b96b40bf44740a377b41b3b42e8e6f` |
| tests.jsonl | `ed2afd3e9e6e92d7a7cf4f97e192204dc0c3e039fa52b8793bf7e2220cae0527` |
| analyzer-delta.json | `4544b166e848ae7966b65de15a62bf4febf0465b706b7c9dbabebcfb338ba502` |
| independent.log | `82c898e381bb65ea6b8b12422e5714121cb4ebe6d1cfbaaf90fe7f14a2f9fd22` |
| Unchanged independent running-timer fixture | `5f64d35bf9c6eb60a2a65de4ce4f86068021a2661bc6aafd18ffae7ac07dddc9` |
| Unchanged independent login/cancellation fixture | `7ef5462c605b43ae105de3007a67ea8b9a6dc2ff4fb9ec96b6f532e9b5e745d9` |

This is an offline checkpoint. It establishes application state and mock notification calls. Candidate-specific Android APK/AAB and iOS simulator/unsigned build results require their own receipts. Signed-device updates, authorized provider accounts and live G4 journeys including actual OS timer presentation/removal remain outstanding. The social identity decision remains open. No server/backend test, external provider, device, publication, or gate operation was performed.
