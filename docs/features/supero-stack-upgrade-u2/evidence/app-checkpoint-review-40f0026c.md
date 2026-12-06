# U2 independent Flutter application checkpoint

**PASS, 100/100 for the assigned application checkpoint.** Exact commit `40f0026cc9dafa201a95ca9cb42e31bb764ffcb2`, issue 7, PlaySpec mono-spec task `supero-stack-upgrade-u2`, phase 7. Reviewer session `/root/prior_fixture_review`, independent of the implementation session, 2026-12-06 Asia/Seoul. The review covers the two findings in the frozen `99260749` report with raw SHA-256 `45ed55b50d4d04cb45a80ae1837a4d91fb7d6babbee4bf9f6c2af5faea937cc3`, the owner lifetime around the picker and the current Flutter test suite.

**Findings:** zero blocking or nonblocking findings in this scope. The preceding 95/100 report's five deducted points are restored: three for ordinary picker behavior and recoverable errors and two for the missing regressions. The application subscore is 25/25 in each previous rubric category. Only the picker changes and full committed suite were revalidated at this revision; the preceding reports identify the earlier checkpoint evidence.

## Confirmed observations

- A gallery selection returned after the first account's logout and a replacement account's activation produced zero reads of the replacement account's bearer. The fake received the original image quality of 30. A separate probe observed the same quality for both camera and gallery.
- A recoverable secure-session read failure in the actual gallery gesture made one sessionSnapshot call, started no picker or upload, and surfaced the Korean failure message on the owning screen after the selection dialog dismissed. The event completed without an unhandled exception.
- A platform camera exception while the owning screen remained mounted displayed that message. A delayed gallery exception after its initiator was removed left the surviving screen free of stale feedback and kept its synthetic profile unchanged. The platform-storage trace contained only the two opening session snapshots. Both probes used the actual photo dialog and callback with synthetic platform fakes.

## Inputs and execution

I verified the accepted spec `c6ad8f9f88fbd12519a8485b21b0c9c17b4239c177ca0b51381837ba2763e753` and plan `277427593ef0d2d593b1a2a3ff837135639c197eb1d60e68b693f5fbe6312392` from immutable Git blobs. The app diff since `99260749` comprises the three files below. I used a new PJ scratch projection, the cached Flutter 3.50.2 SDK, exact dependency lock, synthetic Firebase/Kakao config, an exclusively loopback app endpoint, and mock platform inputs. I made no change to the reviewed tree, GitHub or PlaySpec.

| Committed file | Raw SHA-256 |
| --- | --- |
| flutter/lib/src/utils/util.dart | `439261372c019845c0ef1fcf87531efeea509c46091f8db77a82eefcf62c5cf6` |
| flutter/test/profile_image_error_test.dart | `cc1f7b329757c7c4da54b0691ab5ffa8d8f58e49b29e4769bdf7574d6abc9f89` |
| flutter/test/profile_image_lifetime_test.dart | `1447c1f0d9f2bd3ffa994a3a3d44df0a28e79208a70cb0d358d341c71e53e2f0` |

| Command | Result |
| --- | --- |
| `flutter pub get --offline --enforce-lockfile` | Exit 0 |
| `flutter test --no-pub --concurrency=1 --reporter expanded` | Exit 0, 31/31 exact committed tests, before adding reviewer fixtures |
| `flutter test --no-pub --concurrency=1 --reporter expanded test/reviewer_picker_lifetime_test.dart test/reviewer_picker_error_test.dart test/reviewer_picker_owner_test.dart` | Exit 0, 3/3 independent traces. These include the two earlier adverse cases with corrected expectations. |

| Scratch artifact | Raw SHA-256 |
| --- | --- |
| reviewed-inputs.sha256 | `0a2f5a65a5b9792dacdc3ca680563feabc14d2d4379231d805c0d24c94817bad` |
| pub.log | `d4cb7a3c68b4133b4f6e58c67ff5bfd13725d8021e930388cdc98da8a575919d` |
| test.log | `ab07b6685f7270c0f1a1e1e11479179ba7540a60f7b4f10ba36db874c41d83c7` |
| probes.log | `0782721aca5f23c8e8ae7976587358a79cf379bf5913683e1a6dc03320f8dd6f` |
| fixtures/reviewer_picker_lifetime_test.dart | `0b64a3beb30f9062e329254f2ccf328b06d69a8b9e56517c7a28c01e4a6c786f` |
| fixtures/reviewer_picker_error_test.dart | `bc3dcdf924013e1775e041b53d1eb383b61c9fee6f245be21618f12390a74fde` |
| fixtures/reviewer_picker_owner_test.dart | `754d955d2bc03e7276ab9eaa69ce65632365ce0b716cfdcf6c418fb4ac3e760d` |

Independent limits include camera hardware, physical image compression output, native picker user interaction, native secure-storage migration, API 24/30 launch/update, release APK/AAB, analyzer/outdated, real providers, and overall U2/G3. These have separate evidence owners. This scoped pass does not confer release, merge, deployment or whole-phase approval.
