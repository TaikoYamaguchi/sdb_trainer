# U2 application checkpoint independent rereview

**NEEDS REVISION, 90/100** for `37976feecc618aeeae513c70e629913039804d44`. Issue 7, existing mono-spec task `supero-stack-upgrade-u2`, phase 7. Independent reviewer session `/root/prior_fixture_review`, 2026-12-06, Asia/Seoul. Preceding scored report `app-checkpoint-review-a8a27395.md`, raw SHA-256 `ad33221d311fdd60d354c1ec7c37ab54c55f46bb28fece0855e62e0660c7d3c7`. The present report applies only to app session/provider routes, the local editor and Flutter tests at this exact revision.

## Remaining findings in severity order

1. **High — a profile-image selection begun by the previous account acquires the replacement account's credential context.** In `flutter/lib/src/utils/util.dart` 45–55, the callback retains a provider while a platform picker is outstanding. On return it unconditionally constructs UserImageEdit, whose repository (`lib/repository/user_repository.dart` 428–445) reads the then-current global token for an authenticated upload. The independent trace invoked the actual profile photo dialog, held a fake gallery picker, finished the application's shared logout, activated a different synthetic account through the app adapter, then returned the former account's selected path. The old callback requested sdb_token for the replacement account. The fake deliberately stopped at that read, before delivering a bearer, accessing a file or making a request. Fence the originating account/generation through the await and through the authenticated operation, discard stale results and add a zero-side-effect regression. The dialog intentionally dismisses itself at the start of the pick, so use its owning account/screen as the lifetime boundary.
2. **Medium — the editor's external handler exception escapes the button and bypasses selection restoration.** In `lib/src/widgets/notification_editor.dart` 233–249 the button saves the selection and restores it after the launch Future returns normally. A fake platform throwing PlatformException from the actual button callback produced an uncaught exception and zero restore commands after the saved range. The false result does produce feedback. Restore the range for the still-mounted editor on a thrown result and surface a retryable user-visible failure. The previous stale-target issue itself has been fixed.
3. **Low — the successful wired login regression is still external to the committed suite.** The exact committed tests validate adapter success, actual login-widget disposal and shared logout. I separately exercised the real email login button, repository token exchange, subject and profile verification, storage acknowledgment/readback, login state, user provider and protected-tab selection. The independent test observed exactly one POST /api/token, one profile PATCH, one activation and unchanged workout/theme sentinels. It stopped at the fake analytics after authentication, before FCM. Preserve this coverage in the application suite, as requested by the approved implementation plan. The independent positive trace can be adapted directly. Ancillary account refreshes used fakes and the visibility probe watched the application's real flags through a test shell.

## Earlier findings closed at this revision

- **Cold restore and account deletion.** Disposing the route while a verified historical account is being promoted now leaves the preexisting pair and its new active generation intact. Fresh canceled login remains separately protected. A successful mock server account-deletion reply delivered after the actual profile screen was disposed now clears the account fields, closes login and commits a revoked generation. The request binds the initiating token and compares the returned email and generation.
- **Timer continuity and recovery.** Given the new app-root provider ownership, a synthetic active workout keeps one provider and one timer across an account-scope change. An unavailable secure-storage read surfaces the error with zero writes. The fresh-install rest preference defaults to false. Routine initialization and rest preference loading now complete before a login is published. Older stale generation refusal and mixed prior pair preservation remain covered by the committed tests.
- **Editor targets and detail.** I reran the previous isolated browser and exact five vendored editor JS assets. Ordinary text selection, reset and full document replacement now clear the old target. The committed mixed-content widget test and action-only picker/route tests pass. Prior coverage of ordered notification creation/upload remains green.

## Verification and reproducibility

I checked the approved spec and plan against immutable Git blobs. SHA-256 values are `c6ad8f9f88fbd12519a8485b21b0c9c17b4239c177ca0b51381837ba2763e753` and `277427593ef0d2d593b1a2a3ff837135639c197eb1d60e68b693f5fbe6312392`. Representative raw inputs are account_session.dart `a880b306e073231281da8f3213ce070c4705e34d523fad35224bfbec52378270`, routinetime.dart `e028ca46d42654e3f94d69eb0affb6653efeab3fe628a8755fe211d6633fe79d`, util.dart `eb02f380861ffc77536580b6e3a6a0bc4dc1eca5651ee72dc5d06ec3dcf99dcc`, user_repository.dart `fbb66650ca82830b4d38c615fc56e37f8493fef618289a6a1c0123b3542648f0` and editor.js `c168b24d592170d097d27d3de59e5bbf84c41b9e083a0e95d226a873b4d1d050`.

All Flutter commands ran in a fresh PJ scratch projection of the reviewed source and locked graph using cached Flutter 3.50.2, synthetic Firebase/Kakao config, allowlisted loopback LocalHost, fake platform channels and isolated files. The committed submission test starts its own loopback-only HTTP service. The independent profile and editor regressions performed no network or external launch. The browser used a new profile, blocked host resolution and loaded a local test page. There were no branch, task or remote changes.

| Verification | Result |
| --- | --- |
| `flutter pub get --offline --enforce-lockfile` | Exit 0 |
| `flutter test --no-pub --concurrency=1 --reporter expanded` | Exit 0, 27/27 committed tests, before reviewer fixtures were added |
| `flutter test --no-pub --reporter expanded test/reviewer_37_trace_test.dart` | Exit 0, five corrected prior cases |
| `flutter test --no-pub --reporter expanded test/reviewer_login_success_test.dart` | Exit 0, positive composed email-login coverage |
| `flutter test --no-pub --reporter expanded test/reviewer_picker_test.dart` | Exit 0, reproduces remaining stale-picker finding |
| `flutter test --no-pub --reporter expanded test/reviewer_external_open_test.dart` | Exit 0, reproduces remaining launch-exception finding |
| `python3 editor_probe.py` | Exit 0, expected cleared editor link after plain click, reset and replacement |

During reviewer fixture construction, I corrected an unmatched gallery icon finder to use the actual visible label and supplied the linkDelegate getter required by the platform fake. The final successful traces used the files identified below.

| Artifact | Raw SHA-256 |
| --- | --- |
| reviewed-inputs.sha256 | `00c1c034a95934f262a4352697c229de63ce632c0108497ea54a2aa6eea4b9d8` |
| pub.log | `d4cb7a3c68b4133b4f6e58c67ff5bfd13725d8021e930388cdc98da8a575919d` |
| test.log | `72b5cc3490cdac707717e557097959b98bd22f95395be3078d0eaec88166e038` |
| probes.log | `ee363c9867edc1a6bb14017f4768dd46f48e5c574c77eb3555387cd1cfdef6fe` |
| src/flutter/test/reviewer_37_trace_test.dart | `953087a882a1b0b98bfca35c50582fc3a71f93454586894dbecc4b54432cc8fc` |
| login-success.log | `ea7e03f89642c537b4adbdedb9a7f8366d0beeda3529eba765e5fd4c14f9450b` |
| src/flutter/test/reviewer_login_success_test.dart | `e59f4b49a345293ed4599f8859ca9639a93cfc3ffbd278c01b68a17efe2ba054` |
| picker.log | `f748f523003073b2800881eb02d1e122e182a3a261dcb172c880b1f045b8b778` |
| src/flutter/test/reviewer_picker_test.dart | `cab9483fd7dc2994f8f9ca2a54f956bd9d737f57f5e88cb3360ce5a2439ef4db` |
| external-open.log | `67c50b7ea2a0d50974df1849d932c654d485b3c7a39fbbf56716b42013cb466f` |
| src/flutter/test/reviewer_external_open_test.dart | `57e2382f6328e9f171efb4e5aae31b15f523d48fa100f81a917a435c977d1f83` |
| editor_probe.py | `9d177326b1aea9a002888cd8429ff7c049f05e5b04cbcd5888ae7f04404b53d2` |
| browser-observations.json | `ede591fd21b2e4c69f6726627f671d736ea300a44184461dca29f7a5be90cf18` |

Scoring: account durability and invalidation 25/25. Account/provider routes 20/25, deducting 5 for crossing accounts on late picker return. Editor and notification 22/25, deducting 3 for failed external handoff/selection recovery. Regression evidence 23/25, deducting 2 for the absence of the successful composed path in the committed test suite. The two remaining boundary bugs need independent recheck after fixes.

Native secure-storage code and crash behavior, mounted native WebViews, real providers, hardware/IME, OS picker, native API 24 launch, actual prior API 30 installs and updates, release APK/AAB and U9 are separately owned. This session did not rerun analyze, outdated, native builds or device tests. The phase and PR approval gates remain pending.
