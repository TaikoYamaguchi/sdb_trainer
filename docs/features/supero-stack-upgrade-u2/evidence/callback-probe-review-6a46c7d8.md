# Independent API 24 cancellation fixture revalidation

Exact commit 6a46c7d8ac79cfb9071e42749dc61ec453a103f5. Revalidation of the high finding at b5b555344fea4cedc1840531d16d2daa689256b5.
Independent reviewer session /root/prior_fixture_review, queue job job_20261206T125459Z_a6bedaef26d6, issue #7, existing task supero-stack-upgrade-u2. Reviewed immutable Git blobs and generated a fresh API 24 compile projection using the revision’s own prepare_product.py. The app’s committed credential inputs and native environments were excluded. No reviewed files or workflow state were modified.

**Verdict — PASS for the API 24 release-projection driver and Dart cancellation oracle, 100/100.** No open critical, high, medium or low findings in this scope; no scoring deductions. The earlier high finding is resolved at these bytes.

- With the real initial account restore held, I advanced seven 250-ms polling intervals and observed no automatic button press or SDK call. Invoking the enabled icon prematurely in the test exercised the real product guard and generated zero native requests. Releasing the first empty snapshot allowed the observer to press the actual Kakao icon once. The actual SDK’s Pigeon authorize request had the synthetic host, /oauth/authorize path, test client ID and expected redirect URI. Holding its result for another four seconds yielded no second request or pass. I used the same independent test in a fresh Flutter process for each outcome.
- Returning the exact callback URI with error=access_denied through the genuine SDK Dart API emitted the typed-denial marker once and a single U2_KAKAO_CANCEL_PASS. The real LoginPage remained mounted, and the probe required a final empty native snapshot/generation 0. AccountGeneration.read derives that state only from an absent authority record and absent email and token. The probe did not touch an account writer in any run.
- The same platform CANCELED envelope that produced the earlier false positive now emitted the wrong-type failure and zero pass markers. A generic mismatched redirect error returned by the host also produced zero passes. A valid access_denied URI followed by changed account state (revoked/generation 1) emitted the typed marker but failed the account assertion. No real credentials or external HTTP endpoints were exercised.
- Both shell delivery mechanisms drive actual Android intents. The local denial activity checks HTTPS origin, authorization path, test client and redirect and resolves the callback component. The alternate, restricted to a waiting SDK activity, resumed OS browser/chooser and an observed offline auth host, dispatches to the application package and can send only one attempt. The preflight verifier checks the singular merged callback component/scheme and DEX classes. The revised shell separately requires exactly one sender, one product press, one SDK request, one SDK typed denial, and one Dart pass from the observer. Its direct send and shell echo cannot supply the Dart signals. I ran the literal shell from host_denial=0 through its final checks with a synthetic adb transport. Direct/native sender + valid typed receipt and host alternate + valid typed receipt both passed. Host dispatch alone, generic tab dismissal after dispatch, two senders, and typed receipt without either sender all failed.
- The broader production behavior for real tab-back cancellation is unchanged: only the generated test observer checks accessDenied specifically. The typed refusal distinguishes Android redirect parsing from a local shell action or generic resumed-tab cancellation.

Commands run: allowlisted prepare_product.py and flutter pub get --offline --enforce-lockfile in each fresh projection; flutter test --no-pub --reporter expanded --dart-define=SCENARIO=<redirect|back|broken|altered> --dart-define=CHECKPOINT_EXPECT_PASS=<true|false> test/independent_api24_test.dart (four independent 1/1 successful controls); python3 replay_driver.py (six matching positive/negative driver outcomes). SDK 3.50.2 used a local offline cache. The SDK generated host channel and storage snapshots were controlled by the reviewer. No Android device, release build, ActivityManager or actual system link resolution was exercised in this session. Those claims need the separately supervised native run. Production provider exchanges, API 30 revisions subsequently included in this commit ancestry, and final U2 acceptance are outside the scope.

## Raw SHA-256

Source and replay manifest inputs-and-replays.sha256 has SHA-256 f88c3d8e1f2c0c3ad1ed6f4c30295b6eec35ef0e50230fd0144da37f1f3b6266.

```text
ea194b3a2c8dfda67308afe1a2b7e5f331b58d3dcd82626709f749a56fc973be  6a46c7d8ac79cfb9071e42749dc61ec453a103f5:docs/features/supero-stack-upgrade-u2/spec.md
3af213242cea1216eeaf1de33768eb40962972b30e36c6454f01a4cfb1e1e8b4  6a46c7d8ac79cfb9071e42749dc61ec453a103f5:docs/features/supero-stack-upgrade-u2/plan.md
6c3670836224883dea2cf994675c383575b54cbf9cd6500da171f18fb4a37516  6a46c7d8ac79cfb9071e42749dc61ec453a103f5:.github/workflows/supero-u2-product.yml
792440acd20919dabc2165fe4dcb4c103f421bcca98108946e6306f4fb9039a7  6a46c7d8ac79cfb9071e42749dc61ec453a103f5:flutter/lib/pages/login/login.dart
95abbee209900311dd03e2445dcd3714d43c288d4ba683d1fe84ae1b234c916d  6a46c7d8ac79cfb9071e42749dc61ec453a103f5:flutter/lib/src/utils/account_session.dart
2f6f59e4ed3ecbe62944b832e7f786078a3e5ade30809abe580df09b4b59a935  6a46c7d8ac79cfb9071e42749dc61ec453a103f5:third_party/flutter_secure_storage/android/src/main/java/com/it_nomads/fluttersecurestorage/AccountGeneration.java
71551777ea13504ef35b77e008dd71f4ee38a4626c86054e625bbfee265138da  6a46c7d8ac79cfb9071e42749dc61ec453a103f5:docs/features/supero-stack-upgrade-u2/evidence/android-rehearsal/prepare_product.py
ab34be6341cf7a9ac55cbeb78362b7d1f22bf228b4714e2541caac8c3cd6aa16  6a46c7d8ac79cfb9071e42749dc61ec453a103f5:docs/features/supero-stack-upgrade-u2/evidence/android-rehearsal/product_cancel.dart
294b062610c70d7f311bbf914b4b66e72ba2245c7397886c5fb3f510b57443c0  6a46c7d8ac79cfb9071e42749dc61ec453a103f5:docs/features/supero-stack-upgrade-u2/evidence/android-rehearsal/product_device.sh
e3623a2281241f66605271491f993c27d13ebbd0af11050514cf372dbf67edd6  6a46c7d8ac79cfb9071e42749dc61ec453a103f5:docs/features/supero-stack-upgrade-u2/evidence/android-rehearsal/verify_product.py
a044a5861b4c5c29603861e9a2db76c1ab3beee1d802c768bc7b52685ea7c474  6a46c7d8ac79cfb9071e42749dc61ec453a103f5:docs/features/supero-stack-upgrade-u2/evidence/android-rehearsal/ProductCancelActivity.kt
02f1a9d878a9e08646adf1ee5c7383cfd34ac68dba67ac16e4b0aa142960278a  public-cache/kakao_flutter_sdk_auth-2.1.0/android/src/main/kotlin/com/kakao/sdk/flutter/auth/AuthCodeHandlerActivity.kt
e8404d5cb66d7b4137f2e0ea8e95aa7a07307ae1093009081137c5c4777ad865  public-cache/kakao_flutter_sdk_auth-2.1.0/android/src/main/kotlin/com/kakao/sdk/flutter/auth/RedirectReceiverActivity.kt
aefd4b7ff8aed4e9342c6822453a3499d3017f215a8709d61313f05dadebd838  public-cache/kakao_flutter_sdk_auth-2.1.0/android/src/main/kotlin/com/kakao/sdk/flutter/auth/CustomTabsActivity.kt
aaa4bcb9a9c9f0a6f7ac5b9cf75e29346cb5fb4a8c22b62b7cb3edf0c8744bf3  public-cache/kakao_flutter_sdk_auth-2.1.0/lib/src/platform/auth_platform_native.dart
2e68e2670060794087a41c914bd2e5199d16ff28a15c9c0b7e748d8deefc4b91  public-cache/kakao_flutter_sdk_auth-2.1.0/lib/src/pigeon/auth_messages.g.dart
9c540d61a361e3affc664e2790ca683bf38e4738d69235966c8037365dae06aa  public-cache/kakao_flutter_sdk_common-2.1.0/lib/src/model/kakao_auth_exception.g.dart
df5f51d8f3a3262d39ad82a9892f40747d5b4a7113999f4986d80529ae9b41a2  product-checkout/flutter/lib/pages/login/login.dart
ab34be6341cf7a9ac55cbeb78362b7d1f22bf228b4714e2541caac8c3cd6aa16  product-checkout/flutter/lib/u2_product_cancel.dart
30627a9b2aac3f72a225a4c80c5e2ee9e444e5cb53f51ca0f50f9c137ded6b2a  product-checkout/flutter/test/independent_api24_test.dart
02f3ea067a8c8541f6da69da765fb287c807daa142eebb64ac91b53fc462939a  pub.log
3d348d8f2433c17bdf1e62bcb5f59209d65b0e1fbaa5c383f6f9c6350b6d9acc  prepare.log
060ae3b65bf27ff29df7c95c540e5cb2a44f058dae0ef9e2d1ff0f375e6d5d04  redirect.log
d95cde99394bcde44cdb169e7c0a1fd8c25b5743a5dc30bdf67c1a8f26127eb1  back.log
bd381867a30ae51601f6adcfbe9b4bf5aa3796fc59483e6e3c91d432cd2ad854  broken.log
4ae76fa59bc714e075431a3301689e19b6966327f3a0aa86def48d0b3ea6037b  altered.log
f73165c6c951940649aeb076c65086ec7d0255496a3a318b471a9ef609a3f68a  replay_driver.py
8b6f6965f9f04ba18995b9acbae03d686a06671c943405f5ad6bc817f0209170  driver-tail.sh
0c422f4a773a57de3b40c255bd748613160f1d8daebf7957df352aaede689a11  driver.log
```
