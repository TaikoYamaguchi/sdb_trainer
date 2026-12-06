# U2 independent FCM and reorder checkpoint

Reviewed commit `ba388f4c99714f25e0b52dfd13f20a03e77307c0` against issue #7 and U2 spec `ea194b3a2c8dfda67308afe1a2b7e5f331b58d3dcd82626709f749a56fc973be`. Reviewer session `/root/storage_patch_review`, distinct from the author. Verdict **needs_revision** for FCM compatibility and evidence. The five reorder updates pass this checkpoint.

1. **High — asynchronous failures escape notification settings and opt-out may appear successful.** `firebase_fcm.dart:73–83` drops the foreground-presentation Future and discards the result of the server clear. The caller's try/catch cannot handle the detached error. The actual preferences setter also starts detached SDK updates in `userpreference.dart:60–65`. In separate offline cases, a presentation failure reached the zone error handler while the caller completed successfully, and an HTTP-adapter null result was accepted. Await presentation changes once, validate the clear acknowledgment against the captured identity, and test clear success and failure through the calling path.
2. **Medium — the listener deadline covers only delivery of the ID.** With an immediately emitted ID and pending registration, the exact adapter was still subscribed after 31 seconds. An outstanding login/settings Future can stay pending until the platform call eventually completes. Bound the entire operation and verify disposal on timeouts in either ordering.
3. **Medium — the update fixture's offline mode does not isolate all account paths.** `prepare_product.py` explicitly sets `FCM_ENABLED=false`. Calls to request notification permission and set presentation still occur and the opt-out path dispatches its clear request before testing that flag. A restored session also calls Firebase Analytics from `login.dart:464`. Synthetic tests observed these FCM method invocations, including the HTTP-adapter clear when the stored comment preference is false. Android permission and presentation methods can be local. No external transmission was observed or inferred. For the U2 experiment inject offline messaging, server and analytics adapters and assert counts on every path that runs. Keep local Android channel creation and its existing settings observable.
4. **Medium — the local cancellation check does not establish durable generation continuity.** The request uses the explicitly captured bearer and checks the local epoch before its dispatch. This avoids reading a new account's token and suppresses local supersession, both verified with fakes. A fake native-owner replacement during registration, leaving the isolate epoch intact, still dispatched using the old bearer and wrote an installation ID. `AccountSessions.current` checks only local state. Test durable generation on the asynchronous side-effect boundaries and recheck current notification intent on an overlapping enable/disable. This evidence concerns delayed side effects, not reactivation of a revoked protected route. No real multi-engine or backend trial was run.
5. **Passed — five reorder callers consume normalized indices.** The Flutter 3.50.2 SDK at `7ba05ddf9b7af365a5d690bd7c42718d74a17a75` normalizes downward drop positions before calling `onReorderItem`. Removing the manual decrement is correct in each of the five callbacks. Independent list-state comparison covered 240 old/raw-destination pairs for sizes 1–8, including append and no movement. A drop immediately after its original position now skips the redundant no-op callback, consistent with the framework. Native gestures were outside this static check.

The Firebase Messaging 17.1.0 package documents the onRegistered FID as its direct-send target. Synchronous callback delivery, registration error, listener release, explicit bearer selection, wrong-account response rejection on enable and same-isolate epoch invalidation behaved as intended in offline tests. A secondary analytics/messaging exception after authorization now leads to user feedback and leaves a durably established login usable. The two committed tests exercise the registration helper's success and failure paths. They do not exercise the application settings workflow.

### Verification

The independent test ran exact unmodified function bodies extracted from `firebase_fcm.dart` with synthetic in-process collaborators. The checked-in product source was read from Git blobs. The pinned Dart executable ran `review.dart` with exit 0, confirming nine observations, including the four failure or limitation cases above. No OAuth/FCM calls, device activity, application network endpoints, production files or credentials were used. No release build or hosted result was credited as independent fixture coverage. Score 77/100, deducting 9 for incorrect opt-out outcomes, 5 for missing end-to-end timeout, 5 for incomplete offline evidence and 4 for incomplete generation/intent evidence.

### Raw SHA-256

~~~text
d8678be44de1e8b9d0a6b0b78c03b3d52a7195ce39254da8f4e018771e14d42f  docs/features/supero-stack-upgrade-u2/evidence/agp-patch-review-99260749.md
d6df81d735f55adc1a983616bccabe2f073cbcd59c275d5880d687d00e3a4e46  flutter/lib/pages/exercise/each_plan.dart
a139b3754af180f1a06d8153c516027f5bb83229152ccc25239ad272a2f5857d  flutter/lib/pages/exercise/each_workout.dart
165107b9e5029fc50ee5cc2d766a2e597e798b23ebb5c1abde4d0a649019df10  flutter/lib/pages/exercise/each_workout_search.dart
3155d4bb4b05ebc03d17c1f0006bb3a2184d6e53f756c40e00e5f10b69f0276b  flutter/lib/pages/exercise/exercise.dart
c937ffa2191b4b3d36e12c76f739773f404b2f6b46d0e518dea63706ba9484ee  flutter/lib/pages/feed/friendHistory.dart
d54a9d7be438b992051c5cbb6c3a20c3decaf9ac6bb47e593507cae03164c36e  flutter/lib/pages/login/login.dart
bfe54c262dc6f8adf127f268783db8f0beb0f6a3e8e743afe9bc3b26e72b8d60  flutter/lib/pages/profile/userNotification.dart
107c5e8551ad21904a90f0dc9e35792c09107a5211c497d0ef6847c67b7445a2  flutter/lib/repository/user_repository.dart
eca2c595a81e11a2289fa4a875a5d379d24aac4ede8ecfa24434ad91416301f8  flutter/lib/src/utils/firebase_fcm.dart
702ce819641348b7a30489774aef8fbab4fd545109ff411fccea785a5d11bc88  flutter/test/messaging_registration_test.dart

cd5f45641deab0d6cef0e89884ebe987e6299538fb4428bbbe951da3a28e4792  projected.part
c3da24cd54287603338257de71db1f0cc7f7d0b1e4e9bfb08713047cd491ee78  review.dart
da6865345eb2abcc9329ed30f26643517ceabdce3c896e0e88d61a7a672ceb03  results.log
161c0d01334df85770a5d9ab11e81915cb1332ee6f03e131c43e778332650c8c  Flutter 3.50.2 packages/flutter/lib/src/widgets/reorderable_list.dart
f1ddb33c44aaf48043527c3fa42a3508dcd22811440bc78440ef9901eb11d4e7  firebase_messaging 17.1.0 lib/src/messaging.dart
~~~
