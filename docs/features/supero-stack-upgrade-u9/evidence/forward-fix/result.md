# Android forward fix and predecessor API recovery

**G7 old-client backout remains BLOCKED.** The exercise covers a disposable Android forward update and the mobile workout repositories against the real predecessor API. A signed physical app using that API, iOS data retention, live providers, representative operational recovery and release signing still need their own evidence. The qualification matrix describes the earlier reviewed control. This report supplements its G7/old-client-backout row.

## Device update

Run 47825315681, attempt 1, executed both API 30 cohorts at harness revision `6f387761d92b9d22efb0adeca0e178af8de2eff8`. Build 121 is a historical login, storage and workout projection. Builds 122 and 123 are instrumented full application builds of `af95d62016af1c6c4df9568e9d65cbd55b4bab74` and `c9d43ad86ab872b4d5ca0bb048e6c5a442263d24`. Their product inputs differ only in the workout-discard screen. The per-cohort receiver generated a fresh workout marker.

| Cohort | Historical source | Account, settings and workout after the patch | Android downgrade control |
| --- | --- | --- | --- |
| CBC, storage 9.2.2 | `2fb329303f3863d2c5846e54b2985c52d2fe6ba1` | Generation 1, font 1.1, workout 731, marker `u9-dfb527c64b250d3f`, weight 52, two cold reads | 122 refused over 123 |
| GCM, storage 10.0.0 | `b1f1add7ec9d9ba1fe2ed5b77975696b34427f3f` | Generation 1, font 1.1, workout 731, marker `u9-6c8eed05584286d2`, weight 52, two cold reads | 122 refused over 123 |

Each guest retained package `com.tk_lck.supero`, UID 10130 and its cohort's disposable signing certificate across 121→122→123. On each install the verifier pulled the installed base APK and compared it byte-for-byte with the verified build. The earlier app seeded the synthetic account and workout. The affected app changed the encrypted font setting from 0.9 to 1.1 and edited the workout through the product repository. The repaired app restored the same account to the protected route, recovered the setting and read the edited workout. The host independently checked the receiver snapshot before the update and after both cold reads. Each snapshot contained one create and one edit across two write attempts. The APK digest and data remained intact after Android rejected the downgrade. The signers were generated for the test; the workout resided in the loopback receiver, and startup set FCM_ENABLED to false. [Initial run and raw step identities](android-initial.json) · [CBC device job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47825315681/job/146649997297) · [GCM device job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47825315681/job/146649993268)

The actual discard defect was measured in a widget test on each product revision. With the originating editor detached, the affected screen wrote once to the workout provider and once to the search provider. The corrected screen wrote zero times to each. With the editor attached, confirm wrote once to both and dismissal wrote zero times. Device observations above cover installation and retained state. [Original defect review](../analyzer/discard-review.md)

## Previous-compatible API

The two historical workout repositories and their locked HTTP dependencies each created one row in an isolated PG12 database through the repaired U0 API at `0568da14efab0c96c48b194e28f2eca9259cf93d`. The repaired repository read each original row, changed its name and nested weight from 52 to 57, then both clients reopened it. A separate SQL client recorded row counts 0, 1, 1, 1, 2, 2, 2. Both original IDs and all other nested fields matched. This was a Linux ARM64 repository-to-server run with a synthetic identity. The emulator runs used their loopback receiver. A physical old/new app must still demonstrate login, retries, logout, settings, timers and effects against the recovered API. [Commands and runtime boundaries](api/replay.md) · [Successful and interrupted independent replays](api/review.md)

## Overall gate

The branch has outstanding G1, G3, G4, G5, G7 and auxiliary requirements. The default analyzer's last reviewed run returned 1 with 296 infos. PyPI metadata rechecked during this job lists HTTPX 0.29.0 and Firebase Admin 7.8.0, which declares `httpx[http2]==0.28.1`. Full qualification also needs authorized test devices, signers and provider projects, representative staging load and DB scale/extensions/roles, approved RPO/RTO/maximum write interruption, advisory dispositions and auxiliary usage or explicit exclusion. A complete independent candidate review remains pending. [Overall recovery requirements](../../recovery.md) · [HTTPX release metadata](https://pypi.org/pypi/httpx/0.29.0/json) · [Firebase Admin release metadata](https://pypi.org/pypi/firebase-admin/7.8.0/json)
