# Hosted G4 checks on 201a4ebb

The initial Android and iOS runs used 201a4ebb11976b3f8fdeb006b0b0e30eeff1ea74. The [first-attempt record](attempt1-native.json) includes step outcomes, selected observations, job log hashes, artifact digests and the 20 downloaded file hashes. [Local inverse and correction](correction-review.md)

## Android

The [release build](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49746304997/job/153246664433) reported 74 tests passed. It verified the same test certificate on release APK and AAB. API 24 launched the login view in two processes (2617 and 2729) and handled Kakao cancellation in a third (2861). The network namespace had only loopback. No live login occurred.

| Output | SHA-256 |
| --- | --- |
| APK | 9a79e3d905a2ca4d9c0bfde97f21473eed40fa76ce43782216c3dd6a2af81d79 |
| AAB | a9f4ae7e2d917890f64df9916751224e6e309ebb3a33cfa3ad1758fe8bbbb8e3 |

The [CBC](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49746305001/job/153246663701) and [GCM](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49746305001/job/153246664178) API 30 cohorts upgraded 121 to 122 with matched test signing within each cohort. Each used ten distinct processes. The app closed access during the outage, succeeded on retry, restored on restart, logged out, then reopened revoked. A separate expired seed stayed revoked on restart. Both observed timer presence then cancellation.

## iOS

[Attempt 1](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49746305049/job/153246664188) reported 74 tests passed. The main simulator and unsigned Release builds verified 44 and 42 Mach-O images, respectively. Both reported iOS 15, no tracked input drift and 26 registered classes including FlutterSecureStorageDarwinPlugin. The downloaded Podfile.lock matched the tracked file byte for byte.

The separate synthetic entry point compiled. Installation timed out at 90 seconds. Shutdown also timed out at 90 seconds. The final deletion of the owned simulator succeeded. Neither seed nor recovery ran. This is an infrastructure failure before the probe, with no observed Keychain outcome. The underlying cause is unknown. Raw log SHA-256 f1734079763133b7a89bb4d381d673e7c63db5f4b7ae572a7ad9e4323a63c5bf.

[Attempt 2](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49746305049/job/153264265094) followed `gh run rerun 49746305049 --failed` on unchanged inputs. All 74 tests and the main builds again passed. The [second receipt](attempt2-native.json) matched the first lock, synthetic inputs and both build records except for binary entries. Installation again hit the 90-second timeout on another new simulator. Deletion succeeded. There was no seed or recovery observation. Raw log SHA-256 4ae7047414ccedffe6e5ef361f4beddad6335c7718ca4e5aaff20938925d67be.

Used `gh run view`, `gh api repos/TaikoYamaguchi/sdb_trainer/actions/runs/<run>/attempts/<attempt>/jobs` and `gh api --allow-escape-sequences repos/TaikoYamaguchi/sdb_trainer/actions/jobs/<job>/logs` to verify the exact attempts, logs and steps. Downloaded ios-pods-lock, ios-native-receipts, android-release-runtime-graph and android-guava-release-inventories with `gh run download <run> --name <name> --dir <isolated-directory>`. Compared Podfile.lock with `cmp`. The [drivers](hosted.tar.gz) ([hashes](hosted-members.json)) record the job and artifact queries and checks. Use their dated artifacts and logs for replay since subsequent reruns can change the current attempt.

## Bounded installation follow-up

The new fixture's 90-second default stopped both installs before a Keychain measurement. Give only the single simulator installation a 420-second setup deadline. Record stage duration and completion or failure without command output. Keep the same simulator ownership checks, fresh app, 90-second receipt deadlines, deletion, native build, 75-minute job and qualification criteria. Revert the driver change before reversing the six-file product patch for a source backout. Prior failures remain recorded.

## Replay outcome

**Hosted iOS failed before installation. Cleanup is unconfirmed.** [Job 153282036397](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49756954590/job/153282036397) ran 4aa9706f5938ba0f7dee7af091164591c3ce8889 after [independent review](native-review.md). All 74 tests and both main native builds passed. Flutter tree 95f64d77e0a6db07d791293dcf02fa9706f68ba3 and third_party tree dfdf9169b2e4cb8c3e783c8773dddc0268631cbf are unchanged from 201a4ebb. The probe also compiled. The hosted xcode-27-arm64 runner created simulator 247E570E-AF30-481A-A555-37E2889BE2A9. The boot command returned but readiness timed out after the 240-second limit. Shutdown and deletion each timed out at their 90-second limits. The job ended without confirmation of deletion. No install, app launch, generated Keychain write or recovery ran on this simulator. The 420-second installation path has no successful hosted observation.

Keep the failure open. Confirm disposal of that hosted runner or the named resource through the runner operator before another rehearsal. Do not issue cleanup against a different host or a personal device. Use a fresh authorized simulator on a healthy runner. Require the two storage stage receipts, verified shutdown and deletion. Physical signed upgrades remain separate.

The [replay record](replay.json) and [downloaded receipts](replay.tar.gz) ([hashes](replay-members.json)) bind the exact failure. Used the same job and artifact commands as above. The scratch success check rejected the missing deletion marker. A separate failure-only collector verified the observed sequence and recorded cleanup as unconfirmed. The actual CI stayed red. [U9 qualification](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49756954674/job/153282037823) failed with the same 18 gate lines. Neither the matrix nor its required evidence changed.
