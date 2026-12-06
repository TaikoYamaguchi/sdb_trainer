# Independent Android entry review for issue #7

Reviewer session `/root/u2_android_entry_review`. Examined the Android API 24 disposition, prior upgrade inputs and available hosted execution targets. The chart qualification and remaining PlaySpec implementation work have separate gates.

| Reviewed input | Revision or SHA-256 |
|---|---|
| Issue branch | `3c9450384fd351cae571bad26f90728cb5b63fba` |
| Prior source and Flutter tree | `b1f1add7ec9d9ba1fe2ed5b77975696b34427f3f`, `129248e528cf65e4872217c70f43d1a9a1ad9390` |
| Spec | `a02a4f1b6989ac892d590b88b544dc7c952263cacc19fb905bab2ed033b5a1f9` |
| Plan | `f8e086dfa92b6e8447a0cbf199c9a072640ee7632f2051080a3c7133a31f5965` |
| Prior app lock | `622077722f4bea41a8fe798d371151a636cf3cd69bae355ca0d1c28a72353783` |
| OSS candidate pub lock | `081967cb813291582be82dd9f286803787df61e879e6a76e3d6d2442ee82d057` |

## Findings in severity order

1. **High for an assertion of update fidelity.** Two exact prior plugins cannot compile the untouched source as configured. The app declares API 23/compile 34 and Java 8. Both secure storage 10.0.0 and notifications 21.0.0 declare API 24/compile 36 and Java 17. Notifications requires core-library desugaring. Seven prior plugins in the lock declare minSdk 24 directly. Notifications 21.0.0 takes named arguments for `initialize(settings: ...)`, `show(id: ...)` and `cancel(id: ...)`, while prior `src/utils/notification.dart` calls these positionally. `src/utils/firebase_fcm.dart` also uses the removed Darwin initialization parameter `onDidReceiveLocalNotification`. A laboratory build needs documented SDK/build and mechanical call-signature adaptations while preserving the old native/Dart plugins, app-owned channel, storage and serialization behavior. These source facts leave the historical API 23 install count unknown.
2. **High for an assertion of workout persistence.** `RoutineRepository.loadRoutinedata()` reads `sdb_email` from secure storage, fetches `/api/workout/{email}` and deserializes `Routinedata.fromJson`. `WorkoutPost` and `WorkoutEdit` encode the ordered nested `routinedatas` field as a JSON string inside an outer object. `sdb_initialEx` is written as the empty string by the timer. Engineered JSON stored under an invented secure-storage workout key would misrepresent the prior app path. Exercise the actual repository against a synthetic loopback receiver and compare the provider-visible nested result across the update. The local session, timer/preference state and the unrelated sentinel should be checked on the same installation.
3. **No observed API floor conflict.** Read the 29 Android Gradle modules in the resolved package configuration. Their minimums are at most API 24 inclusive, resolving Flutter and FlutterFire shared properties. `path_provider_android` 2.3.1 calls the JNI wrappers through the real FFI import; jni 1.2.1/jni_flutter 1.1.0 declare API 21. The selected Flutter engine includes an Android x64 target. The default ads path selects Google Mobile Ads 25.5.0 (API 24 per its release notes); the Next-Gen path is opt-in. Firebase BoM 35.2.0 resolves `firebase-analytics` 24.0.0, `firebase-auth` 25.0.0, `firebase-common` 23.0.0 and `firebase-messaging` 26.0.2. Inspected 13 public OSS Android archive manifests. The two Firebase AARs inspected (Common/Messaging) require 24. AndroidX Core 1.19.0 requires minSdk 23 and compile SDK 37. The other sampled AndroidX artifacts had floors 21–23. Firebase Auth's plugin changelog specifically sets API 24 for BoM 35. Candidate release-runtime resolution and manifest merge remain necessary.
4. **Device availability verified.** Hosted run 47647052911 at workflow commit `6a846ed141a546c2ffdaf9dc0333b8f2cc8e7eab` booted x86_64 AOSP API 24 and 30 under KVM with adb/emulator running in a loopback-only host network namespace. Both jobs succeeded and print the actual guest API levels. The earlier API 24 run had booted but failed a shell airplane-mode broadcast. Reuse the successful isolation recipe before launching each signed build. [API 24 log](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47647052911/job/146074278974) · [API 30 log](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47647052911/job/146074278678)

## Verification and limits

Reviewed via `git rev-parse`, `git show`, SHA-256, live Google Maven BoM/POM and AAR XML, package Gradle and JNI source inspection, and `gh run view --log`. The prior app identifies itself as `com.tk_lck.supero` version `1.5.9+121`. The high-priority channel is allocated by the Firebase foreground setup, and the old chronometer path uses channel `Supero` and notification ID 0. The independently observed API24/30 environments contained no application build in these runs. Store lineage, an APK/AAB, final runtime dependency graph, actual launch and signed in-place retention/fault/retry remain unverified. Commercial chart archives and user data were outside this review.

Selected raw SHA-256 anchors:

| Input | SHA-256 |
|---|---|
| Prior notifications Gradle | `f914ed38e5f5cc06530cb8d8febc2fece6875224b3d7197a9199ba2daca4ea55` |
| Prior storage Gradle | `fb3f1ba13d13bf65100650463db89a720294c7d8ac45148050956e17fcd1512f` |
| Prior notification Dart API | `e3c4062d3f4fcedbae563613af4fee8aa2f177b9f41f048c9173afb44530354b` |
| Prior app notification helper | `29ba077b9bc7dbab25abef190e4478b0a7e8ea54576f370cf132fb3a01f7a176` |
| Prior app FCM helper | `2d0ea17188cfe6ff26e8b45d4ab2367a13276abfa9c1e6ba604b746ceb8f4ceb` |
| Prior app workout repository | `491c72c288318a4ce38a8095650d8189d2719f283aead78986cb02de1c61f607` |
| Candidate Core 1.19.0 AAR manifest | `c318047f6df1c1ba5effe02f49e854d33af76864fb1f03702e53fbc50deef9e5` |
| Candidate Firebase Common AAR manifest | `5f36caf41c217aa6df40cac8159c2e4aa5c7b539370471c23cc16a7038f8efdb` |
| Candidate Firebase Messaging AAR manifest | `e819e404affe326a6282d9131620b46502866246308e6e136a38e387155d1833` |

**Verdict.** The supplied source, floor decision and hosted targets support continuing the scratch Android rehearsal. The implementation gate stays pending for signed builds and actual app behavior. Static entry evidence scores 90/100: 4 points deducted for the unresolved release-runtime classpath and merge, 6 for unbuilt and unexercised prior-app fidelity. No new operator version or support decision is needed from these checks. [Google Mobile Ads migration guide](https://developers.google.com/admob/android/migration?hl=en) · [Firebase BoM 35.2.0](https://dl.google.com/dl/android/maven2/com/google/firebase/firebase-bom/35.2.0/firebase-bom-35.2.0.pom)
