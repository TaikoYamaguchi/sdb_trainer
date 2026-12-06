# Independent U4 timer and provider handoff checkpoint

**Verdict. Needs revision for two reproducible timer failures on `73be7bf318019ae3ca48578e9b985686c7498029`.** All 56 committed Flutter tests passed, the analyzer added no diagnostics, and a separate invite-share regression passed. The independent timer checks failed through the timer provider and actual login control. Reviewer session `/root/u4_spec_validation`. Root Git tree `1fd57fb12e35312398d1e09f66cdc685d5c8fe45`, Flutter tree `6854810d481b5a5232686372540108e12ba4f67d`.

## Findings

1. **High. A pending chronometer cancellation can block an otherwise verified account from signing in.** initializeAccountProviders awaits the timer's restore at login.dart:469, before publishing the verified user or showing the protected screen. The new pending-stop branch calls the native cancellation at routinetime.dart:191–196 and propagates a plugin refusal. Against the actual email login control, the test observed two successful exchange/verification requests, one secure activation, one refused cancellation, the pending marker retained and **zero protected screens**. Keep durable cancellation retryable; native tray cleanup must allow a verified login to finish. Preserve the existing distinction between unreadable persisted timer data and a peripheral notification failure. See plan step 4's app/timer independence and the two spec rows for account navigation and timer recovery.
2. **High. A running workout cannot recover in the same process after a transient native display failure during restoration.** routinetime.dart:212 sets the periodic ticker before awaiting notification display at line 230. The provider sets its running flag and routine index only after that await. When show(0) throws once, the next restore returns early because the ticker is active (line 189). With a valid persisted running workout at index 4, two restore calls left **isstarted=false, index=-1 and one show attempt**. Ensure the active timer, restored index, ticker and presentation retry remain consistent across a failed show; the existing stored workout should remain usable on a subsequent successful retry. The older implementation also contains this ordering. Its failure affects the requested running-workout recovery on this candidate.

Both counterexamples used scratch-only tests, synthetic storage and recording notification method channels. `reviewer-timer-final.log` SHA-256 `71d64bc4d251b6b7e5d0c07cbdfc7aa41a5a02a29a1d93d1098efb16bd1cb0d1`, exit 1. The first test used a functioning secure store and failed only the first native show. The login test changed the passing committed login harness only to seed the pending timer marker, refuse the native cancel and measure protected navigation.

## Source and passing checks

- The new committed timer test holds the first start, checks two taps share the same pending future, observes one native show, then refuses one cancel before a fresh provider performs the second cancel. The recovered state is stopped and the intent is cleared. This covers a successful native retry on restart.
- LoginPage's optional GoogleAccountPrompt defaults to the platform adapter. The test invokes the actual Google button twice, holds the synthetic selection, checks that no exchange or activation precedes release, and observes one prompt, two server calls, one activation, the expected account provider and the protected route. The social POST stub accepts any POST path in this Google case. This establishes the tested client handoff and counts. It provides no provider credential verification or native OAuth evidence.
- The invite dialog keeps the in-flight flag on the button State across rebuilds. A separate recording-platform widget test drove the actual Share button, changed the application theme mid-flight, tapped again, dismissed the dialog and navigated. There was exactly one share with a nonempty anchor. Late completion preserved the new screen. `reviewer-share.log`, exit 0.
- All four previously compared guard source/test files match the archived guard revision. Eleven of the twelve push source/test members match the previous push checkpoint. The changed member is login.dart, whose diff is the optional Google prompt wiring. The registration implementation, session store, notification entry points and selected auth/FCM repository class bodies retain their previously checked bytes. The complete Flutter tree differs from the previous candidate.

## Full locked replay

Under `/Users/chanwook.lee/PJ/scratch/u4-final-offline-73be7bf3.lt5CZ1`, the isolated synthetic projection contains 619 allowlisted paths. Flutter 3.50.2/Dart 3.14.2 resolved the frozen lock offline, exit 0, SHA-256 before and after `b54a0c73d03e1e5dea8918f8f0722db7e87f960b27cfd22cdac663fd224a95ca`. The tool rewrote only the projected analyzer settings, to the same known hash as the baseline. The clean committed test suite was run before adding the reviewer probes. `flutter test --no-pub --machine` exited 0 with 56 successes in 23 files and zero skips. `flutter analyze --no-pub` exited 1 with zero errors, 26 warnings and 2,475 infos. The severity/code/message/path multiset against `ce06857314eb302ea4adf6f0f0883cc69a17cdcf` had zero additions and 40 removed infos.

| Evidence | SHA-256 |
| --- | --- |
| projection-hashes.json | `3926938716327908782de160fa850bbcea7ee788ceb124f34734cf675c3d84f0` |
| source-equivalence.json | `f7c701747c02c14981153960483ce17ce82dc48c6b03c7f611fabcf7ba6ab09d` |
| tests.jsonl | `4ed0fb577515264b3da4bb90581f54aa99d1dc0f4ddbee5b8aae369a815f5c9a` |
| test-inventory.json | `ba64cc8143d5b5b83dadb8361445855649b55f57f74471874fe21f3e5c250d05` |
| analyze.log | `53834d037030b18d4c46fe99a0b95502b338a2ca74eca891336b2e3ad78a73a7` |
| analyzer-delta.json | `e5a395e30fb3bad83b6d04eb37555e02b82aabaee87bcdb5bdb6307a83a171d2` |

## Limits

Hosted Android and iOS build runs are separate from this local checkpoint and require exact candidate receipts. Signed installation/update, sandbox OAuth/FCM/APNs and the actual native notification tray, share sheet, IME, mail and ad observations remain unverified here. New offline failures require a current-revision recheck after correction. No backend/DB or live provider, tracked file edits, gate calls or publication occurred.
