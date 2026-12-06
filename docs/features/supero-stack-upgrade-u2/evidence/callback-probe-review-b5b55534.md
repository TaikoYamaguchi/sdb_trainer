# Independent API 24 cancellation fixture review

Exact commit b5b555344fea4cedc1840531d16d2daa689256b5. Diff base 93505790a03cd7267048dff97ef022e2d28272ee. 
Independent reviewer session /root/prior_fixture_review, queue job job_20261206T125459Z_a6bedaef26d6, issue #7, existing task supero-stack-upgrade-u2. Reviewed immutable Git blobs and generated a fresh API 24 compile projection using the revision’s own prepare_product.py. The app’s committed credential inputs and native environments were excluded. No reviewed files or workflow state were modified.

**Verdict — needs revision, 75/100.** One high finding, 25 points deducted. No other in-scope findings.

The genuine SDK has two distinct ways to signal cancellation. A returned callback URI whose query has error=access_denied becomes KakaoAuthException(accessDenied). CustomTabsActivity.onResume also sends native CANCELED when the tab is dismissed before a callback. At this revision the app legitimately handles either condition, but the synthetic observer marks both as the same successful denial. Using the real generated LoginPage, SDK 2.1.0 Pigeon authorize call and unmodified exerciseLabCancellation I returned only the SDK’s generic CANCELED error envelope. No callback URI was returned. It emitted U2_KAKAO_CANCEL_PASS and a clean native account snapshot was observed. In the shell driver, host_denial represents dispatch of a package-scoped VIEW intent; it cannot itself establish that the URI completed the adapter. This left the fallback and test activity receipts unable to distinguish a delivered synthetic error URI from independent tab dismissal.

The initial button guard itself works. With the first real restore method-channel snapshot held, the enabled icon was visible for 1.75 seconds of fake time; the observer did not press it, and a manual premature invocation remained subject to the real product busy guard. Following release, the observer called the actual button exactly once and reached the genuine Kakao Dart native request. No network or Android guest was used. The native/device receipt and final phase gate are outside this fixture review.

Commands: allowlisted prepare_product.py; flutter pub get --offline --enforce-lockfile; flutter test --no-pub --reporter expanded --dart-define=SCENARIO=back test/independent_api24_test.dart. All ran in reviewer scratch. The negative reproducer passed 1/1 by reproducing the false-positive marker.

## Raw SHA-256

Source and replay manifest inputs-and-replays.sha256 has SHA-256 2a367eb6c5542b5de2b5a589ceb63359bcf292c9df37f2a3bb7e3a429c146407.

```text
ea194b3a2c8dfda67308afe1a2b7e5f331b58d3dcd82626709f749a56fc973be  b5b555344fea4cedc1840531d16d2daa689256b5:docs/features/supero-stack-upgrade-u2/spec.md
3af213242cea1216eeaf1de33768eb40962972b30e36c6454f01a4cfb1e1e8b4  b5b555344fea4cedc1840531d16d2daa689256b5:docs/features/supero-stack-upgrade-u2/plan.md
6c3670836224883dea2cf994675c383575b54cbf9cd6500da171f18fb4a37516  b5b555344fea4cedc1840531d16d2daa689256b5:.github/workflows/supero-u2-product.yml
792440acd20919dabc2165fe4dcb4c103f421bcca98108946e6306f4fb9039a7  b5b555344fea4cedc1840531d16d2daa689256b5:flutter/lib/pages/login/login.dart
95abbee209900311dd03e2445dcd3714d43c288d4ba683d1fe84ae1b234c916d  b5b555344fea4cedc1840531d16d2daa689256b5:flutter/lib/src/utils/account_session.dart
2f6f59e4ed3ecbe62944b832e7f786078a3e5ade30809abe580df09b4b59a935  b5b555344fea4cedc1840531d16d2daa689256b5:third_party/flutter_secure_storage/android/src/main/java/com/it_nomads/fluttersecurestorage/AccountGeneration.java
1ad3531357ee5204587edf0a6616d870316774af6632154747b22701bcd58c58  b5b555344fea4cedc1840531d16d2daa689256b5:docs/features/supero-stack-upgrade-u2/evidence/android-rehearsal/prepare_product.py
82f335f9dc5e6cde2ca1a1f8c3791f8bf1fc2e3b09dfadbe304379642de50784  b5b555344fea4cedc1840531d16d2daa689256b5:docs/features/supero-stack-upgrade-u2/evidence/android-rehearsal/product_cancel.dart
1ad70f0d33b2e760eb0d37d9ccdf74b72f7b31fcf26016c21808d4efd7aa154d  b5b555344fea4cedc1840531d16d2daa689256b5:docs/features/supero-stack-upgrade-u2/evidence/android-rehearsal/product_device.sh
e3623a2281241f66605271491f993c27d13ebbd0af11050514cf372dbf67edd6  b5b555344fea4cedc1840531d16d2daa689256b5:docs/features/supero-stack-upgrade-u2/evidence/android-rehearsal/verify_product.py
a044a5861b4c5c29603861e9a2db76c1ab3beee1d802c768bc7b52685ea7c474  b5b555344fea4cedc1840531d16d2daa689256b5:docs/features/supero-stack-upgrade-u2/evidence/android-rehearsal/ProductCancelActivity.kt
02f1a9d878a9e08646adf1ee5c7383cfd34ac68dba67ac16e4b0aa142960278a  public-cache/kakao_flutter_sdk_auth-2.1.0/android/src/main/kotlin/com/kakao/sdk/flutter/auth/AuthCodeHandlerActivity.kt
e8404d5cb66d7b4137f2e0ea8e95aa7a07307ae1093009081137c5c4777ad865  public-cache/kakao_flutter_sdk_auth-2.1.0/android/src/main/kotlin/com/kakao/sdk/flutter/auth/RedirectReceiverActivity.kt
aefd4b7ff8aed4e9342c6822453a3499d3017f215a8709d61313f05dadebd838  public-cache/kakao_flutter_sdk_auth-2.1.0/android/src/main/kotlin/com/kakao/sdk/flutter/auth/CustomTabsActivity.kt
aaa4bcb9a9c9f0a6f7ac5b9cf75e29346cb5fb4a8c22b62b7cb3edf0c8744bf3  public-cache/kakao_flutter_sdk_auth-2.1.0/lib/src/platform/auth_platform_native.dart
2e68e2670060794087a41c914bd2e5199d16ff28a15c9c0b7e748d8deefc4b91  public-cache/kakao_flutter_sdk_auth-2.1.0/lib/src/pigeon/auth_messages.g.dart
9c540d61a361e3affc664e2790ca683bf38e4738d69235966c8037365dae06aa  public-cache/kakao_flutter_sdk_common-2.1.0/lib/src/model/kakao_auth_exception.g.dart
108ca01969f04cf7218c693f3bd543a6b56f99ba7a23abeda45bb7afe0aac6f6  product-checkout/flutter/lib/pages/login/login.dart
82f335f9dc5e6cde2ca1a1f8c3791f8bf1fc2e3b09dfadbe304379642de50784  product-checkout/flutter/lib/u2_product_cancel.dart
30627a9b2aac3f72a225a4c80c5e2ee9e444e5cb53f51ca0f50f9c137ded6b2a  product-checkout/flutter/test/independent_api24_test.dart
02f3ea067a8c8541f6da69da765fb287c807daa142eebb64ac91b53fc462939a  pub.log
08459ff2b31d011d8ef3bf38f3d4fdb4195e28d32323d8c75ce96c60004061a5  prepare.log
952a2b76cc9833e915101ee2038a3f2a374dd197fd2d7545e02a831df43c6a17  back.log
```
