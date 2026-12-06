# Supplemental offline push permission verification

**Result. One test passed at commit `52656cef94607db3ada629ba80b375451135558d`.** The independently executed fixture verified cleanup of an active persisted Firebase installation ID (FID) after push permission denial. A concurrent settings check and a later repeated check produced a single cleanup. Reviewer session `/root/u4_spec_validation`.

| Evidence from fixture assertions | Result |
| --- | --- |
| Permission requests | One for two concurrent settings checks. A third, sequential settings check brought the total to two. Both requests returned denied. |
| Native registration and unregistration | Zero registration attempts. Exactly one unregister, and its release event carried the stored FID. The foreground-presentation mock received the alert flag false exactly once. |
| Account association | One mock request carried the active account's fixture bearer and an empty FCM token. Product code calls HTTP PATCH for this request. The mock asserts host, bearer and decoded body. |
| Storage | The legacy token entry was absent and the persisted registration state was released. |
| Streams and local display | Both registration and unregistration streams had zero remaining listeners. A stale registration event preceded the final assertions. The queued synthetic message produced zero local notification show calls. |

The fixture started with a persisted active registration and a matching synthetic generation-4 account. It initialized no in-memory foreground registration, and its synthetic message omitted the send timestamp. The product rejects messages lacking an active in-memory registration or qualifying timestamp. The zero-display assertion establishes the outcome for this input. Suppression of an otherwise deliverable message and removal of a previously active long-lived registration listener remain outside this fixture. The short-lived unregistration listener was exercised through the mock's synchronous release event. Physical OS prompts, Firebase delivery, and live server behavior also remain outside this offline result.

The runner used the existing exact synthetic Flutter projection, Flutter 3.50.2 / Dart 3.14.2, its frozen project dependencies and an in-process HTTP mock that asserts the loopback host. The command was `flutter test --no-pub --concurrency=1 --reporter expanded reviewer_checks/denied_permission_test.dart` and exited 0. This supplemental case is separate from the previously reported 57 tests. The files below identify the exact evidence.

| Artifact | SHA-256 |
| --- | --- |
| [Executed fixture](/Users/chanwook.lee/PJ/scratch/u4-timer-final-52656cef.P58Y8q/work/flutter/reviewer_checks/denied_permission_test.dart) | `162f602dc4c71fef10eabba8308a5912e7a8961753fa05b705d75d35122e0d21` |
| [Raw runner log](/Users/chanwook.lee/PJ/scratch/u4-denied-review-52656cef.uZbr9x/run.log) | `5f428965637a70b96e7a8b70bfb97ba39880d35db12bc8505a4fe7a2cb479415` |
| [Input hashes](/Users/chanwook.lee/PJ/scratch/u4-denied-review-52656cef.uZbr9x/inputs.sha256) | `27bf7a967dd40c048467dff820442675e0589af9c9a1220ab3e7471144d30f7a` |
| Synthetic profile fixture | `cd165632382472a4c3c57daaf0a597cd847c530ac038e3e24329439bba0efec7` |
| firebase_fcm.dart, identical to target Git bytes | `dc3f2e6018bd9ca26b48c31b17cade8848858a21e5e1992590bd15c8415c5d7a` |
| push_registration.dart, identical to target Git bytes | `251ed59f5cdb5556fe181578ba46ec4a034bb3e4e9e06dc1bcb80378358b42e3` |
| Dependency lock | `b54a0c73d03e1e5dea8918f8f0722db7e87f960b27cfd22cdac663fd224a95ca` |
