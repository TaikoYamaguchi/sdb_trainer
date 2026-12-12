# U9 interview evidence publication audit

Independent reviewer session `/root/u9_interview_publication_audit`. Issue #14, PlaySpec `supero-stack-upgrade-u9`. Verdict **PASS for the interview evidence publication at 1f592cf4. U9 release qualification remains BLOCKED.**

## Findings in severity order

1. **Release blocker.** The push run on the published head failed with exit 1 after both preconnection checks and 11 checker tests passed. Its log reports a changed candidate, pending independent qualification, failure of G1/all-latest and G3/analyzer, and 13 blocked groups. These cover the signed iOS archive, six physical-device/identity/provider journeys, representative recovery, advisories, old-client backout, operational checklist, representative load and auxiliary qualification. The job log SHA-256 is `e5c8f082527cc07b2bf39dee2e78f10e50de2fc174c0a9065766c4e3f45a55ef`. [Final-head job 146848127860](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47881775248/job/146848127860)
2. **Publication integrity.** No discrepancy found in the reviewed handoffs, archived reports, source correspondence, or hosted checks. The handoff attributes the four successful native jobs to the tested product and explicitly withholds release readiness.

## Evidence

The remote U9 branch resolved to `1f592cf4e1dcf229478a4a78f1f4d6f64a8be9be`. Merged U8 PR #24 resolves to `4d8c1d06775e44975a36cb0940be507ddfe38e85`, tree `d514c85047bbd526ad1c5ede8a55dac9b345f22c`. Git ancestry connects U8, the preceding interview control `f6d13de5f494d8d50592049378f9fb2a437a093b`, tested product `3d0177b31d12c620a99cad9b374d532955b7a937`, local evidence `2d001b61f0daf7a5d76e1bd0636a25b545a17fa9` and publication, in order. The last two commits changed only evidence and handoffs. The product and both successors have identical Flutter tree `fee56863c87155ff98e582f7479aeec4e85bbaba` and library tree `d3f68f4741b22fc984abc94a8f021b3f2041845f`. The only product Flutter differences from the preceding control are the interview page and provider. All 32 receipt input hashes match Git blobs on both product and published commits. [Published commit](https://github.com/TaikoYamaguchi/sdb_trainer/commit/1f592cf4e1dcf229478a4a78f1f4d6f64a8be9be)

I matched the archived native report and machine receipt to reviewer-owned originals byte for byte. I fetched the four product workflow runs, all five raw job logs, and all four uploaded archives from GitHub. Attempt, branch, commit, job identity, status, log bytes and SHA-256 matched. The ZIP sizes, GitHub digests and all 13 member hashes matched the receipt. Each native job succeeded on attempt 1.

| Hosted job on product 3d0177b3 | Result |
| --- | --- |
| [Android release and API 24](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47876889227/job/146830857790) | APK/AAB build and first/cold launches passed |
| [API 30 CBC](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47876888814/job/146830857729) | Upgrade passed with eleven ordered app-side observations |
| [API 30 GCM](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47876888814/job/146830857069) | Upgrade passed with eleven ordered app-side observations |
| [iOS](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47876889312/job/146830856703) | Simulator and unsigned arm64 device builds passed |
| [Product U9 qualification](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47876889170/job/146830859039) | Failed |

The local product and rollback reviewers' reports match their originals. I checked seven indexed author files, all 15 indexed independent outputs, four superseded controls, the archived rollback audit hash and its command output hashes. Its restored Flutter tree matches the preceding control's `46ed59fdcb0ba56136d159d8b17d79b132bcf501`. The retained rollback run passed the active, empty-object, covered and disposed controls. The analyzer archive contains 244 final infos, zero warnings/errors and 244 paired surviving tuples. The only removed control info was `use_build_context_synchronously` on interview.dart line 1238, column 41. The recorded default analyzer exit is 1.

| Published artifact | SHA-256 |
| --- | --- |
| U9 result.md | `9e41fda927ead6b05a3b4b629dfe55d8d4bb40b5b51e49b038351baa47195c39` |
| Interview result.md | `d2a64ae748bdcce432f9da534bc6d8c5f9d05ceaeef5ede4ece0b109eb5157e9` |
| native.json | `23eb12da4f9ddd5be96c34bc941ed54036834cff9331f2009ec29c5c207f877e` |
| native-review.md | `73e3c6e01f0d2feb9d265e0a8c24c758bda22f57d5f2f08a49bc82fbc7f0682c` |
| local-review.md | `a19e699d25d9e977d10150fef1c73a45521f5ca0e1749d4f97316d4ead9725a8` |
| evidence-review.md | `079e9314a4f80c102df98292c4b1bb584a5e73c5c4f98ffb104311252bf6e4b2` |

**Verification limits.** This publication audit compared archived executions and hosted outputs. The native runs used emulators, synthetic accounts/receivers and unsigned iOS builds. The Android uploads retain inventories and graphs, with APK/AAB hashes recorded in builder logs. The independent local and rollback executions remain at their documented revisions. Production, real-device/provider, representative staging/recovery, and full candidate qualification require separate evidence.
