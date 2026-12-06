# Push permission transition on an active foreground registration

**Independent result for commit `52656cef94607db3ada629ba80b375451135558d`. The supplemental test passed, 1/1.** Before permission denial, an eligible foreground message reached the local plugin's show method once. After denial, a different message ID carrying the same previously eligible send timestamp and Android notification content produced zero additional show calls. This resolves the prior fixture's positive-control limitation for the application's foreground handler.

| Step | Evidence |
| --- | --- |
| Register with permission granted | The fixture started with a released receipt and a signed-in synthetic account. It observed the onRegistered listener while registration was pending, emitted the FID, waited for registration to finish, and checked that the FID was stored. |
| Establish that the message can display | The fixture recorded its send timestamp after registration completed. Passing message ID before to the foreground handler produced exactly one native-channel show call. |
| Deny and repeat settings | The two concurrent denied settings calls made a single additional permission request. A later sequential settings check made another, giving three requests including the original grant. The test observed one registration, one unregister, and foreground-presentation alert flags true then false. |
| Check cleanup and delivery | The HTTP mock received two authorized requests with token values equal to the FID, then empty, indicating one clear. It enforced the loopback host and synthetic account bearer. The local token was absent, the stored receipt was released, and both registration and release event streams had zero remaining listeners. Message ID after, with the same timestamp, left the total show count at one. |

The independently executed file was byte-identical to the supplied companion. It ran alone under Flutter 3.50.2 / Dart 3.14.2 with the frozen dependencies, using `flutter test --no-pub --concurrency=1 --reporter expanded reviewer_checks/permission_transition_test.dart`, exit 0. The checked product push sources matched their raw target Git blobs. This is one supplemental fixture, separate from the frozen 57-test suite and the previous denied-permission supplemental. The fixture calls the app's foreground handler directly and records mock plugin invocations. Physical OS display, Firebase transport and live server behavior remain outside its scope. The reviewer session was `/root/u4_spec_validation`.

| Evidence | SHA-256 |
| --- | --- |
| [Executed fixture](/Users/chanwook.lee/PJ/scratch/u4-timer-final-52656cef.P58Y8q/work/flutter/reviewer_checks/permission_transition_test.dart) | `eaf284a2fdd4cb594859bffc5e17b17ed5bb3b6d8337f290e463fd45c2e13859` |
| [Raw runner log](/Users/chanwook.lee/PJ/scratch/u4-permission-transition-52656cef.KKSt43/run.log) | `ac51c41f7081713798ebfbedaf99589c52c1c50aca1c3a9493d1b1a54ee7a0e0` |
| [Input hashes](/Users/chanwook.lee/PJ/scratch/u4-permission-transition-52656cef.KKSt43/inputs.sha256) | `a45ce34e0f2cfd1b638d01ecee4166d477074c0fb97c3d799ba8e71792c636ee` |
