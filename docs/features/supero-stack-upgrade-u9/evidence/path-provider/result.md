# Direct path_provider dependency

Product `e83f21ae48e5ff411dffcfecbb35847365e6c1fa` declares the package already used for photo edits and shared-feed files. The resolver moved path_provider 2.1.6 from transitive to direct main. Both iOS lock assertions now require SHA-256 `5f4e36b64b1de3b1d1b91b2775b08bdb3ac59baac9815ae1f39d76acc2d6b35a`. The published control is `095cd47410cf87eca05cdbf60067c4125db85e38`. [Plan and scope](plan.md) · [Independent plan review](plan-review.md)

| Check | Control | Product |
|---|---:|---:|
| Packages including the app | 240 | 240 |
| Direct main dependencies | 55 | 56 |
| Direct development dependencies | 8 | 8 |
| Default analyzer exit | 1 | 1 |
| Info diagnostics | 233 | 231 |
| Original Flutter identities passed | 61 | 61 |
| Synthetic storage-channel cases passed | 2 | 2 |

All selected versions, sources, archive hashes and native platform plugin registrations matched. The only removed diagnostics were at `lib/pages/feed/photo_editer.dart:10:8` and `lib/src/utils/feedCard.dart:6:8`. The Android external-directory, documents and temporary-directory calls retained their success and missing-path behavior in synthetic channel tests. The public archive and license hashes matched the U0 audit. The independent reviewer reversed the three-file product patch in a disposable clone, recovered the complete parent Git tree and reproduced its 233 diagnostics, original suite and storage results. [Graph comparison](graphs.json.gz) · [Location ledgers](occurrences.json.gz) · [Independent review](product-review.md) · [Audit and rollback](product-audit.json)

The December 12 registry query compared 91 historical and current direct records. The 79 original U0 records comprised 53 Dart and 26 Python candidates. The package advisory query returned zero matches among the 233 hosted Pub, 104 installed Python and three npm versions queried. Service images, OS packages and native libraries retain their own advisory checks. [Dated registry and query inventory](registry.json.gz)

On the committed synthetic projection, 15 ordinary and 95 delayed workout cases passed. All 185 statistics edit/deletion cases, nine pagination cases, 24 interview cases, four screen cases, and the preceding provider, mobile, timer and public-consumer controls passed their existing oracles. The named-argument negative reproduced its expected exit 254. The local receipt records the commands, exits, identities and digests for both ordinary suites and the targeted cases. [Local invocation and result ledger](local-replay.json.gz) · [Storage-channel fixture](path_storage_test.dart)

The separate workout replay matched 201 original case identities across the route, public-interface and overlap suites. All passed. Receiver comparisons found 29 elapsed-time values differed by one second within the established tolerance. [Reviewer findings](prior-review.md) · [Case identities and receiver checks](prior-regressions.json)

The owner authorized engineering to proceed assuming administrative verification. The independent pgAdmin login, retained registrations and 53→56→53 schema rehearsal carry forward with their tested inputs. Firebase Admin 7.8.0 requires HTTPX 0.28.1; this is the selected engineering tuple. The strict target is HTTPX 0.29.0. The local G0 commands passed 64 and 12 refusal cases and the checker passed eleven tests. Aggregate qualification exited 1 with G1/all-latest and G3/analyzer failed and thirteen blocked rows. Signed-device, real-provider, identity, representative recovery/load, operational, advisory, backout and auxiliary evidence remains necessary. [Qualification output](qualification.json) · [Owner disposition and independent review](https://github.com/TaikoYamaguchi/sdb_trainer/issues/14#issuecomment-7647199964)

The manifest change triggered the current Android release, CBC/GCM upgrade, iOS native and aggregate workflows. The separate three-install forward-fix workflow is path-filtered to its rehearsal. Its historical run retains its original revision. The old-client backout gate stays open.

## Hosted verification

Android APK/AAB compilation, API 24 launch, the CBC and GCM API 30 upgrades, and iOS simulator and unsigned arm64 builds passed on the product SHA. The original CBC historical-app build received HTTP 429 from Maven Central. Replaying the failed job on the same SHA produced all eleven expected observations. The iOS log contained both lock confirmations. The independent reviewer verified four ZIP archives and thirteen members, including native dependency and binary inventories. Physical devices, production signing and real providers retain their own requirements. [Hosted review](native-review.md) · [Job IDs, attempts, archive and member hashes](native.json)
