# Issue 14 recovery and independent checks

Job `job_20261215T232055Z_4ce02548192c` resumed `supero-stack-upgrade-u9` at `067c2c42b3fcd9512ca6d5440e139adccaa53912`. The merged master base is `4d8c1d06775e44975a36cb0940be507ddfe38e85`. [Server plan](plan.md) SHA-256 `9dac16a29ece83d7daa727f55185e72ec93b0f74c12985ec4cac7cf3cc6cdea5` governs product `be749c730fe6ea5362d7f6afa63599ca679515c6`. Its backend tree `f46f1444754de48b1ecc79d6b5af8aa7066efe6a` persists at the [mobile publication](../mobile-dec12/hosted-review.md). The [December 12 owner direction](https://github.com/TaikoYamaguchi/sdb_trainer/issues/14#issuecomment-7646946218) accepts admin verification for engineering progression and the tested Firebase Admin 7.8.0 / HTTPX 0.28.1 tuple. No field attestation is inferred.

## Release findings

[Hosted verification on the mobile publication](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49673909869) passed eleven gate tests, then withheld qualification. The current candidate differs from the historical matrix, independent full qualification is pending, G1/all-latest and G3/analyzer fail, and thirteen rows are blocked. The field, advisory, auxiliary and operational evidence requirements in the [release report](../../result.md) remain open.

## Independent mobile publication review

Session `/root/mobile_publication` verified remote `7036dae5264b742759031ce3bc173a9989f535ec`, tree `cefa2603a207c0b9334cdf98d1ec156e58b99ec0`. Scoped PASS, 99/100. The two high findings were resolved. The CBC retry is present with its original failure, retained GCM counts once, and the corrected historical collector captured the paired classpaths. Android displayed 40 names with the 61-test aggregate (−1). iOS displayed all 61, matching the 61 local identities. The reviewer used Git remote and object checks, gh api/run, SHA-256, gzip, jq and Python comparisons for 58 source hashes, ten logs, six archives and 23 members. The reviewer did not dispatch CI or exercise devices or providers. The run above finished after the review.

| Mobile file | SHA-256 at publication |
|---|---|
| hosted.json.gz | `06f0249af2a608a5fe10a430c1f10c7ae307ba37fbb2b4a71591567660d6a757` |
| android-corrected.json.gz | `a4374a7ae19865aa46cd8c34a84e4a67e8d772da559429626610381938c49d52` |
| hosted-review.md | `f22480a9a664ace825d3883220691e093e2fd0ef74288c08f4dff573775378d9` |
| maven-advisory.json | `7772e6c660a4a6040e7acdf0013ae5b3acc778e8b74b147f9c1333962646bbf1` |
| native-members.json | `3b0c4e9f8e3d224586bcc6d961d7e717538686cb8b8eb9291fc48524e40628cd` |
| result.md | `7f114e04fe87a5867fd3ab3d677d03c4cf95a065aa9ad1b9d12aa5fdad167783` |

## Worker, process and database evidence

Session `/root/server_receipts` first returned **needs revision, 79/100** at the resumed head. The two exact-image overlays lacked completion and teardown (high, −9). The worker restart-policy run stopped mid-case (high, −7). SQL and worker image IDs differed from the installed freeze (medium, −5). The original PG12/PG19 member, SQL, wire and graph receipts survived the interruption. The reviewer verified the original 59 regression and 64 graph entries, 52 test identities and 28 client observations and eleven SQL snapshots per engine.

The author ran `python3 -B scripts/u6_rehearsal.py negative` and `python3 -B scripts/u8_rehearsal.py negative` in the issue tree and synthetic projection. With all 76 refusals checked, the author verified labels, mounts, network, project and image ownership before removing only the interrupted test resources. The first identity check stopped because the restart test replaces both backend and worker containers. The second checked the replacement containers against the generated models and exact image before teardown. The [archive](runtime-receipts.tar.gz) preserves the original observations and `review/owned.log` for 68b3580a79f6, 9cf60541d756 and dbeee06ff328. Independent project-filtered checks also covered the completed fixtures.

On the published mobile parent the author ran `python3 -B exact_overlay.py dev` and `python3 -B exact_overlay.py prod`, then `python3 -B complete.py` and `python3 -B typed.py`. Each [overlay](overlays.json) used the same frozen API and worker image, six healthy services on an internal network, and zero public ports. Restarted PostgreSQL, Redis and worker recovered. Both held requests returned 206 and committed two views. The blocked requests returned 503 with no committed view. Each overlay refused nine unsafe cases and drained five tasks in 82.61 s and 82.69 s respectively. The original production-style rebuild and its psycopg2 metadata differences remain separate. The [image comparison](runtime-audit.json) ties both SQL R3 arms at 512ff633 to all twelve filesystem layers of 648f6dcb.

The interrupted U5 overlay was first replayed on a fresh build with `python3 -B worker.py <projection> be749c730fe6ea5362d7f6afa63599ca679515c6`. To remove uncertainty over separate builds, the author ran `python3 -B pin.py CASE` for matrix, expanded, boundaries, edges, envelopes, drain and overlay. The wrapper supplied the frozen image under a unique test tag, checked the live runner ID and retained the existing PG19, Redis and preconnection controls. Each arm ran seven safety cases and all 52 baseline tests before its scenario, then removed its owned fixture. `python3 -B worker-reconcile.py` checked the [actual effects](g6-observations.json) against the U5 decision. The two matrices recorded 25 sends / 13 accepts for twelve intents and 73 / 37 for 33. Pre-effect broker gaps recovered once each. Both restart policies saw one acceptance after a pre-effect stall and two after an ambiguous prior acceptance. Three sends exhausted the budget even when no reply returned. Redelivery and duplicate ACKs produced no further sends.

The same independent session rechecked the corrections on `7036dae5264b742759031ce3bc173a9989f535ec` using Git, jq, SHA-256 and Python archive and oracle comparisons. **Scoped PASS, 98/100.** No high or medium finding remained. The earlier backlog, Redis backout, synthetic credential, legacy example and handoff have source-level coverage only (−2). The reviewer verified 127 archive members, 61 original hashes and 32 image records. The review was read-only and did not independently launch Docker, access databases or exercise external services. This verdict covers only the artifacts below.

| Server artifact | Reviewed SHA-256 |
|---|---|
| [Runtime audit](runtime-audit.json) | `6c3481f28ad5fff9e885724f0f303d06d2744963dacd339f45299507cb4dff5e` |
| [Runtime manifest](runtime-files.json) | `9254f5404bafdce5d2ac3fa39bc9cae35e3d620fbd9077c13419edf1418dd717` |
| [Raw receipts](runtime-receipts.tar.gz) | `9d9e6ac9f40f39388693a53a595fbf943814fe7dba52c680bae6c05b04e6be15` |
| [Worker observations](g6-observations.json) | `22c421a1b0ccc4e2bf69de43d156ab19ea4ae436ca6c0f917a475c3bf010b3a0` |
| [Overlays](overlays.json) | `159120f6bb602ec4078c9b19f327fc5cad430568a70882c877757ed99ecc690d` |
| [Server identities](server-members.json) | `25b3bc0579b8fc96638159b013271137f199fde103c61c5edec2d99cfdc450c1` |

The archived drivers are execution records. They refer to the original synthetic projections, local image IDs and scratch directories. They require equivalent isolated inputs before replay. Private fixture configuration and generated keys are excluded.

## Local synthetic load

Session `/root/joined_review` independently recomputed the [ABBA comparison](load/comparison.json) on parent `7036dae5264b742759031ce3bc173a9989f535ec` against the same server plan. **Pooled synthetic threshold PASS, 98/100. Representative staging BLOCKED.** The reviewer used `git rev-parse`, `git diff --name-only`, `git show`, SHA-256, jq and Python to recompute all 1,600 HTTP observations. The author ran `python3 -B load.py <synthetic-candidate-projection>` with the [recorded driver](load/load.py), [client](../performance/client.py), isolated PG19 projects, two fixed data rows, and matching resource limits. Each of two workers scheduled ten requests per second. Each run excluded its first 100 responses, then measured 300. The driver checked the immutable images and unchanged SQL rows, verified ownership before removal and checked absence at teardown.

| Order | Runtime | Measured p95 | Measured errors |
|---|---|---:|---:|
| [1](load/1-baseline.json) | Previous | 16.162 ms | 0/300 |
| [2](load/2-candidate.json) | Candidate | 17.396 ms | 0/300 |
| [3](load/3-candidate.json) | Candidate | 20.498 ms | 0/300 |
| [4](load/4-baseline.json) | Previous | 18.458 ms | 0/300 |

Nearest rank 570 of 600 increased from 17.767 to 18.977 ms (+6.8104%). The error-rate change was 0.000 percentage points. The pooled comparison meets the 10% and 0.1 percentage-point limits. The first pair increased 7.635% and the second increased **11.052%**, above the latency threshold individually. The largest measured dispatch delay was 41.116 ms. Timing uncertainty cost two points. Four unrelated containers stayed active, and the ELK replay used a separate concurrent VM. A loopback test of one Uvicorn process cannot establish representative performance or attribute the change to one package.

The comparison SHA-256 is `3cb53a4db871898dc9f1cb305d10c0e49a1bcf8190143f9aa90aaacc94529ba2`. Its driver, client and four raw hashes are embedded. The [driver log](load/load.log) SHA-256 is `f1336aa5548e09861ce8fa9bbf84965927a843001b43c10e458a37e8f0936a23`, and the [client image](load/client-image.log) receipt SHA-256 is `f80bd8aea2d0f99b5c8c4907968bbf251f43f03d7c5ec6cea291363b08242307`. This review did not access Docker or databases directly.

## Joined API, worker and search

The [original receipt](joined/previous.json) at be749c73 and its [process record](joined/previous-process.json) cover the actual Compose build path. Session `/root/joined_review` compared it with 067c2c42 using Git object hashes, jq and Python. **Source-matched regression PASS, 93/100.** The reviewer verified 157 projected files plus the offline stub, 89 staged hashes, nine overlay inputs, three probe hashes and 99 runtime observations. Separate builds left the precise image inventory unresolved (high, −4). Live network, receiver and teardown records were missing (high, −3). The original raw SHA-256 is `510eb086ca2ef2a3bf25ca7e8412994f1a37112c9cfd8ed009bdf4e25e386944`. The wrapper record is `5219e8a31eac8941c31a1548a728dca6d54117707bb5e0b993725d6fa30a6fac`.

The author ran `python3 -B joined.py` using the same synthetic projection and the previously emptied U8 VM. The first import looked up the OCI config digest as an image ID and was refused before fixture startup. The VM was empty at shutdown. The second used the [saved ARM64 manifest](joined/image.json) verified against the config digest, all twelve layers and 104 installed distributions. The [driver](joined/joined.py) generated a [replay of the pinned runner](joined/joined-run.py) that selected that manifest directly for both services. This supplementary run skipped the rebuild while retaining the 89-file context check, original product probes and health budgets. The ordinary build remains covered by the first run.

The [live observations](joined/runtime.json) show PostgreSQL ready in 3.772 s of 120 s and the full stack in 46.064 s of 240 s. All nine service IDs were the only members of the internal network. The API returned the stored row, the worker completed its broker task, and Kibana found the request once. The worker journal held three accepted synthetic destinations, one per intent, matching history, comment and mention. Both comment reads returned 200 with matched detail. ELK restores returned 4, 5 and 4 hits. The repeated rollback retained 14 and normal Compose exposed 15. [Before](joined/before.json) and [after](joined/after.json) inspections found no containers, volumes or extra networks. [Process hashes](joined/process.json) and [exit codes](joined/run.txt) include VM shutdown. No device push was attempted.

On `dd6796f241db84093306eed0d33193d30321328a`, session `/root/joined_review` rechecked the pending replay using Git, SHA-256, jq and read-only Python inventory, layer and oracle comparisons. **Scoped synthetic joined G6 PASS, 100/100, no deductions.** Both high findings closed on this replay. The reviewer recomputed the archive, manifest, config and compressed and uncompressed layer digests, reconstructed the installed inventory, matched all service IDs, worker journal and shared Nginx/Logstash volume, and checked shutdown. The historical 99 observations differed only in twelve run-specific values. This was an independent audit of execution records. The reviewer did not launch the stack or exercise actual FCM, devices or operational workloads.

| Joined record | SHA-256 |
|---|---|
| runtime.json | `702d9cfb71cd53f8c8d823ff1ec3d0f6351da406f9f221f43a8e2b148822b769` |
| image.json | `0405d592fca884ccd09679cb6dcc6e48b6d5b95b7ed3f498687fc23871841c9c` |
| joined.py | `e4f1a617d70e552bb48927ded273798f30490dca5dd71d97eb775b66b5b4e7ad` |
| joined-run.py | `a434cf690dd3bd4f28c1c3ee55f37d9707b85c7162533ca51d74eae2f1ca9231` |
| process.json | `7138c16b4e1bdf1e50bc31cbb86f2c22931269e6f21966f6e6d7e69b8e753f71` |
| before.json and after.json | `c7b85fb814fec59d006afcef7cf20ceb1c62e10d2a05bf91d7efe1ce98ba1c5f` |
| Original scan bindings | `e5da19595571d3572c1889aee5ce5bc4dac09b5f58273b9e8ee5f57fa4d411ae` |
| Saved ARM64 image | `80e3d84dd2d2e24472dacbbea8961b6d0b1979ecf9c74257a4d35d02775d5675` |

## Isolated performance repeat

The first local study above retains the original observations including the second pair's regression. To remove competing workloads, the author ran `python3 -B solo.py` in a dedicated local ARM64 VM. The first preparation [refused the nested workspace](load/idle/solo-refusal.txt). The next [stopped during cleanup](load/idle/solo-uri.txt) because the SQL URI shadowed the engine URI. Each attempt left an empty engine. The corrected driver uses a direct test projection and distinct addresses. No interrupted sample enters either completed comparison.

[Process output](load/idle/process.txt) records G0 preconnection controls, four runs and shutdown. [Before](load/idle/solo-before.json) and [after](load/idle/solo-after.json) there were no containers, volumes or non-default networks. The [image inventory](load/idle/solo-bindings.json) binds both loaded manifest digests to their frozen index, layers and distributions. Each of the four separate projects used 300 requests. Baseline, candidate, candidate and baseline p95 values were 18.225, 18.838, 19.542 and 19.643 ms. The [pooled result](load/idle/comparison.json) was 19.345 → 19.289 ms (−0.29%), with no errors in 600 requests per arm. Both synthetic thresholds held. G7 still needs a representative matched staging run.

[Hosted qualification on 34112359](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49676629545) exited 1. G1/all-latest and G3/analyzer failed, thirteen groups remain blocked and independent full qualification remains pending.

Session `/root/joined_review` audited these 13 files on `34112359992f834fcbc8e9e08bcac6d7e6254766` with Git, SHA-256, jq, rg and read-only Python comparisons. **Scoped synthetic PASS, 99/100.** Host contention and representative workload remain unknown. The workspace refusal and address collision are resolved. The reviewer reconstructed 1,600 request identities, the 5 s warmup and 15 s measurement, SQL and resource invariants, both 104-distribution inventories, all twelve layers on both sides and owned teardown. Neither providers nor credentials were used. Pair p95 changes were +3.364% and −0.514%. Dispatch lag reached 30.853 ms (−1). Timing starts at dispatch, so a repeatable improvement cannot be inferred. The reviewer inspected stored records without live runtime access.

```text
85a860f3885a2c100417ef84c6ba15bf5de5669cc406e918bba21e18fc202e8c  1-baseline.json
875d0593f34d2b673de8ab6eff907f9316acd9ef7d91e66a1dc7e79772708925  2-candidate.json
5e2936c9eb15f7e62994887689a9f02747cac97573d30717d512dcadab8f1d34  3-candidate.json
82c692ac634b8e883acd7dd62831ce2af72d4e26aac6354b6148f9b6a19a84b9  4-baseline.json
304a84214849951e8da6672e2f1c7dd4860f64f5f182c8fe3467f27358c5a84f  comparison.json
94456b6e0887a5d5465ad598e5bbbbfff5c4b75fea65ee92daeb4c8d417fcabf  process.txt
c7b85fb814fec59d006afcef7cf20ceb1c62e10d2a05bf91d7efe1ce98ba1c5f  solo-after.json
c7b85fb814fec59d006afcef7cf20ceb1c62e10d2a05bf91d7efe1ce98ba1c5f  solo-before.json
d5fd40affafe8a55f42e5f5cd72e443dc125e3907f262e567ce36411a398207f  solo-bindings.json
78081f87d585c1cbe8b963052e1e332700734d5e235d9c3365598f4b68c075e2  solo-refusal.txt
9bcbee6a9b5cfc0373c858f91240c0ce47f5133f8a74e3f72ea666ed175fcabd  solo-run.py
d99c18ab31a5ef77ea60b7b564d7481a3a1abae8386795f07c1f7ba913563b11  solo-uri.txt
b47ac1d5f8a73c8584528d2397e5c53d5616af705e1c529756873aba07b04ea3  solo.py
8a4532cfded2cf7809ecc10da7871c797df84e2883ff14d94df103159c6c68cb  solo.log
```
