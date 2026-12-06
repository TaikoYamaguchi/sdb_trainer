# U4 phase progression and outstanding qualification

On 2026-12-07 the owner instructed the operator to proceed on the assumption that U4 works. This decision amends the U4 exit condition in the total specification, phase plan and U4 task for this run. It applies to issue #9 and the dependency on its merged PR for U5. The implementation baseline is `52656cef94607db3ada629ba80b375451135558d` and the evidence handoff is `0d241b03bf8944acd2e63349abc3ba9e1a707da6`.

U4 may proceed through independent PlaySpec validation, PR review and merge using the recorded offline regression and native build evidence. Each hosted platform passed 57 tests. Android produced a release APK and AAB and passed isolated API 24 startup. iOS produced a simulator build and an unsigned device build. Default Flutter analysis exited 1 with inherited diagnostics, zero errors and zero newly introduced diagnostics. The owner accepts this evidence for phase progression. The next dependency is satisfied when the reviewed U4 PR actually merges.

The unexecuted live G3/G4 rows remain BLOCKED for qualification. U9 inherits the physical-device journeys, same-signer upgrade and Keychain checks, actual OAuth and notification delivery, and the outstanding identity-assurance scope decision. The default analyzer outcome and the existing Firebase Admin/HTTPX compatibility exception also remain visible at final integration. A release-readiness claim requires its own evidence or a separate owner decision on the outstanding scope. This decision grants no deployment, store publication or production access.

[U4 results and live matrix](../supero-stack-upgrade-u4/result.md) · [Independent native build review](https://github.com/TaikoYamaguchi/sdb_trainer/issues/9#issuecomment-7465480519)
