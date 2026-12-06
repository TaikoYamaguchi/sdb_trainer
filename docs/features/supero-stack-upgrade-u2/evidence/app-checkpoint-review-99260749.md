# Independent U2 application checkpoint

**NEEDS REVISION, 95/100** for commit `992607498474673364287b77be7270140f5c8521`. Reviewer `/root/prior_fixture_review` in a separate read-only session, 2026-12-06 Asia/Seoul. Issue 7, mono-spec task `supero-stack-upgrade-u2`, phase 7. The preceding review of `37976fee` is checked in with raw SHA-256 `5f88310e884e78869356ecf10a721d83078d587f52475caf08b5e206dc13fb71`.

## Findings

1. **Medium — a failed account snapshot or picker is uncaught in the rewritten photo gesture.** `flutter/lib/src/utils/util.dart` 45–55, 100–106 and 133–140. Both gallery and camera buttons invoke the asynchronous helper and dismiss the dialog. The helper awaits the newly required active-session snapshot, the picker and the upload without handling a failure. I drove the real gallery button with a mock transient store failure (RETRY_IO). The method-channel trace contained exactly one sessionSnapshot call. No picker or upload started, a PlatformException escaped the event Future, and the owner showed no feedback. Handle active-owner failures with actionable feedback and keep departed/superseded gestures silent. Preserve existing provider/session state. The same error boundary should cover the affected platform picker.
2. **Medium — the refactor changes the normal quality of every profile photo.** The previous app supplied `imageQuality: 30` when invoking ImagePicker.pickImage. The new code passes only the source. The revised method imports an existing picker operation into the U2 account boundary. The upgrade scope preserves the previous application behavior. A fake receiving the actual ImagePickerOptions confirmed the gallery call no longer requests 30. Restore the original compression setting and assert it at the platform boundary. This finding concerns the changed request options. I did not measure device-specific JPEG byte size.

## Corrections independently confirmed

- The former-account gallery result is now discarded after a same-process logout and new account login. The owning widget and login epoch are checked, UserImageEdit uses the initiating token instead of looking up the replacement account's token, and the result is checked against the initiating account before publication. The previous adverse trace now observes zero replacement-account token reads.
- A native external-launch PlatformException now produces the Korean error message, records one attempted launch and restores the editor range. The previous success/cancel and editor-content tests remain green.
- The positive login composition is now an application-owned test. It drives the actual LoginPage button, repository exchange, profile check, readback and application account flags. It observes one accepted exchange, one verification, one activation, body tab 1 and preserved workout/theme sentinels. The protected marker is supplied by the synthetic shell. Ancillary provider calls and analytics/FCM are bounded by fakes as intended.

## Revisions, execution and limits

I recomputed the approved specification SHA-256 `c6ad8f9f88fbd12519a8485b21b0c9c17b4239c177ca0b51381837ba2763e753` and plan SHA-256 `277427593ef0d2d593b1a2a3ff837135639c197eb1d60e68b693f5fbe6312392`. I read immutable Git blobs and ran tests in an independent PJ scratch projection with Flutter 3.50.2 and the locked dependency graph. Synthetic Firebase/Kakao/localhost inputs and per-test mock channels or loopback-only HTTP isolated all account, picker and editor behavior. No reviewed tree, issue or task state was edited.

| Exact input | Raw SHA-256 |
| --- | --- |
| flutter/lib/repository/user_repository.dart | `46dece765e7f3b53cbb109c210571281bbc36e835fea03a65850418a07c718e7` |
| flutter/lib/src/utils/util.dart | `3f3971c5bef004362ce179017957fb1c1e578bd26071a590ae32921faa7334e4` |
| flutter/lib/src/widgets/notification_editor.dart | `c8678fc4ac60b1b08c16d0cd3c304c4a54d693570415b0a8f670a31b2a150cf1` |
| flutter/test/editor_route_test.dart | `d2a4f8d9a1b8d15bc11b454cb0ba19dd6e0d60ee4e6431fdff4f7411cf6bd310` |
| flutter/test/login_success_test.dart | `0b457a2a294cbdd8da4e968a716f914fa8ee4629ef09ac2688cb9ebc9de01b3f` |
| flutter/test/profile_image_lifetime_test.dart | `0c79e4e3fbab6162a8930bd4b151c9247aacb99ca82970cb3f0319ad8f0a4b04` |

| Command | Outcome |
| --- | --- |
| `flutter pub get --offline --enforce-lockfile` | Exit 0 |
| `flutter test --no-pub --concurrency=1 --reporter expanded` | Exit 0, 30/30 committed tests before adding reviewer probes |
| `flutter test --no-pub --concurrency=1 --reporter expanded test/reviewer_picker_lifetime_test.dart test/reviewer_editor_error_test.dart test/reviewer_picker_error_test.dart` | Exit 0, three independent observation tests. The first combines expected stale-result refusal with the changed quality observation and the third confirms the outstanding error behavior. |

| Reviewer artifact | Raw SHA-256 |
| --- | --- |
| reviewed-inputs.sha256 | `6fb0fb674982e5b34ab55c8dfaea0c356ebe10a618d1294b5b48af49c209723e` |
| pub.log | `d4cb7a3c68b4133b4f6e58c67ff5bfd13725d8021e930388cdc98da8a575919d` |
| test.log | `d550f7768586f6789eca2826ded8dc81d272262ff29a43ece4f795984dc552cc` |
| probes.log | `af11f9a12467d7679886e89c97408ea460c6efd94badf36edbbf10a8f8ff2532` |
| src/flutter/test/reviewer_editor_error_test.dart | `1ba8458e8096413476c27b4fef397665859ae7b7156b14203292db21048c64ff` |
| src/flutter/test/reviewer_picker_error_test.dart | `3dbea6de03e1a320ffaceae4dc3c16e4dc6b6003d25b731c0e77e6e52abb6838` |
| src/flutter/test/reviewer_picker_lifetime_test.dart | `3fcd76e803026676abad22d1138292980e49b8aa021583bec185f7a674d64612` |

Scoring: account durability and invalidation 25/25; account/provider routes 22/25, deducting 3 for the changed picker defaults and uncaught failure; editor/notification 25/25; regression coverage 23/25, deducting 2 for missing quality and active failure cases. The reviews of the preceding commits provide previously scoped history. Actual native store behavior, APK/AAB compilation, API 24/30 installs, images obtained from an actual OS picker, mobile WebViews, live OAuth/FCM and U9 are separate. I did not run analyze, outdated, release builds, OS devices or provider calls for this rereview. No full-phase gate or PR advancement is claimed.
