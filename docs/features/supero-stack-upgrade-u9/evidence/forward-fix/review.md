# Independent Android recovery verification

**Approved for the two emulator cohorts and the widget control, 100/100.** Session `/root/g7_evidence_review` reviewed the final evidence commit `5ae41ecf342f1f82ea4c0e323d15d4732b32a1d5`, tree `5f216927cbb742480488a64b5e4dbfb6587fd002`. The reviewer reported zero remaining findings for this scope.

| Reviewed artifact | SHA-256 |
| --- | --- |
| [Initial two-cohort receipt](android-initial.json) | `62b46735f2ec847590a44a56266189a32cb629ff3fe45f4c220311a3a6255ca8` |
| [Strict attempt 1](android-strict-attempt-1.json) | `d684e3bdbd42cfd301939cf5731459308662cc45901af77a156226aa63603598` |
| [Strict attempt 2](android-strict-attempt-2.json) | `01fccfa814642bca241566357efcc4c37d652fb43a18f29f014f736b5b7e742b` |
| [Scoped result](result.md) | `806701b5b857d71bb4252a4bf59a0b6914bac15c381c5ad38a6c19f89527d485` |
| [Recovery handoff](../../recovery.md) | `fd1dd631dd93a859548fe82a777ad9be1a15106aba100b7394e23cd6a52e9de2` |
| [U9 result](../../result.md) | `28a0383f1f6ba95b5fdb63032578dcec34e9ccac81a1163447d3629af3e7847f` |

The reviewer independently downloaded the original job logs and compared the package, certificate, installed APK hashes, UID, cold-start process IDs, on-device observations, raw snapshot hashes, two writes and downgrade refusals. In the strict workflow, CBC executed in attempt 1 and GCM executed in attempt 2. The CBC entry carried into attempt 2 reproduced the original timestamps and log bytes. Both attempts and the failed Kotlin dependency fetch are preserved. The reviewer verified the scoped result's commands, local links, affected file hashes and coverage limits.

In a fresh offline Flutter projection the reviewer exercised the three discard widget cases on each revision. The affected detached screen produced exactly one assertion failure with the expected empty list and actual [0]. The repaired detached screen made zero writes. The reviewer traced the reported counts to the two providers. The hardened parser accepted both genuine logs and rejected eight altered logs plus execution with assertions disabled. The earlier low-severity concern about accepting unrelated errors in the failing case was resolved.

| Independent widget replay | SHA-256 |
| --- | --- |
| Instrumented fixture | `d249e7adac16cba237ce19da1b6d5d81e79a598eb7d802386870d2284dcf7fb2` |
| Affected events, exit 1 | `dfffb5e1ed0439e41a362a9c59189083cb2844cd3fe95fbe6e9f31b2fea2afe3` |
| Repaired events, exit 0 | `fe2a1a7a64a1ea05f5ce241afcb4ab658a429daf9dd45d062e6a2c57307fcdd8` |

The reviewer replayed the widgets and local sender/receiver and gate checks, and inspected the hosted emulator evidence. The predecessor API and SQL measurements received a separate independent replay. Physical devices, real provider delivery, production signing, operational recovery/load and the final release decision remain open. [Predecessor review](api/review.md)
