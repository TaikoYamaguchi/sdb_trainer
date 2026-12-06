# Independent U4 handoff audit

**Verdict.** The blocked implementation handoff is consistent with the reviewed offline results and remaining qualification requirements. One low-severity wording correction would keep the permission test's scope precise. No new product or gate validation was performed.

| Reference | Identifier |
| --- | --- |
| Reviewed handoff | 4743b6141b4273518f7d7092ebc665dc80088d46 |
| Product under test | 52656cef94607db3ada629ba80b375451135558d |
| Shared Flutter tree | 36bc94edc84a8e19b6867047b81ba0bfc88e14dd |
| result.md SHA-256 | eb8017b4bb1fee3aec5fa90a056bdd16b18b2a88a006251f8e87777c8f796ff8 |
| Approved spec / plan SHA-256 | 30d1d787fb599d9c0eb148aa71e0d9a0a973485e4c266717437e3b0689a51273 / cae0db9e638308449b5930f53dc82d2f6d3ac9b5e3085a3b3fb6402505f9bcfb |
| Reviewer | /root/u4_environment_review |

## Findings in severity order

1. **Low, result.md lines 36 and 47.** The account's synthetic FID is registered. The test then calls `presentForegroundMessage` directly for each message and records the local notification plugin's `show` method. Saying the FID “delivered” the message implies observation of a dispatch path beyond the handler under test. The direct handler invocation also qualifies the opening description that the supplemental tests use production Flutter controls. Suggested correction for line 47: “With the synthetic FID registered and permission granted, the fixture called the foreground handler with a timely message and recorded one Android notification show call.” The linked review and blocked device rows already identify native transport and tray delivery as open.

## Verified evidence

- The two commits have the same Flutter tree. All 27 changed paths are under the U4 documentation directory. All 21 relative Markdown link occurrences in result.md resolve at the reviewed revision. The four supplemental Dart files have the raw SHA-256 values cited by the independent reviewers. These fixtures supplement the 57 committed tests.
- The baseline reviewer recorded 43 passing tests. The exact candidate's independent raw inventory contains 57 successes in 23 files and zero skips, exit 0. The two additional independent timer cases are separately recorded. The author's test and analyzer log hashes match the handoff. The frozen lock and projection hashes agree with the identified evidence.
- The analyzer delta records 0 errors, 26 warnings and 2,515 infos on the baseline and 0 errors, 26 warnings and 2,474 infos on the candidate. No new diagnostics and 41 removed infos match the handoff. Default analyzer exit 1 and the zero-exit requirement are explicit. The interim Firebase Admin 7.8.0/HTTPX 0.28.1 resolution and strict 0.29.0 conflict are documented in the baseline review. U9 retains the latest-version decision.
- The Apple and returning-Kakao evidence distinguishes the simulated credential, application requests and recorded activation from native identity verification. The supplemental push reports substantiate registration and cleanup call counts, listener removal and the one-to-zero new show calls after denial. No device success, real provider identity assurance or production qualification is asserted by the final disposition.

## Unresolved conditions

PlaySpec remains in implementation. The native Android and iOS rows are explicitly pending at this snapshot and are under separate CI review. The missing signed upgrade inputs, authorized device and project/account references, iOS archive and provisioning block the required G3/G4 device matrices. Those matrices require documented outcomes for install/update and cold restoration, real login and chooser success/cancel/re-entry, provider delivery and taps, push suppression, timer removal, media/IME and native handoffs. The owner decision on the server identity contract remains a prerequisite for end-to-end assurance. The handoff requires exact-candidate independent review before gate advance. Prior spec/plan approval applies to those documents.

## Scope and reproduction

The audit used Git objects and the result's cited evidence and qualification requirements. It checked snapshot identity, the committed evidence and the corresponding existing offline logs. It did not query the job service, rerun the product, probe devices or providers, or assess whether resources exist outside the named handoff. Native job outcomes and external registry/PR state were outside the scope. No repository or gate state was changed.

From this scratch directory, run `python3.15 -I audit.py`. It checks Git tree identities, changed-file scope, local link targets, supplemental fixture hashes, candidate counts, diagnostics, and source evidence hashes. The output is preserved in checks.txt. sources.sha256 identifies exact repository and raw evidence bytes. Reviewer finding and line numbers apply to the handoff revision above.
