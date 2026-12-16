# U9 qualification at 941d3258

**BLOCKED.** The current tree still fails strict Python resolution and default Flutter analysis. Thirteen groups lack required evidence. Leave [the matrix](../../qualification.json) and [its review](../../qualification-review.json) intact. This comparison grants zero current passing rows. The [actual gate](gate.txt) additionally reports candidate drift and pending independent qualification.

## Why the old review cannot follow this tree

The reviewer examined `26a517781c8597151dc4817c0c18e41eb7c558bb`. The review first appeared at `db32ba0ec848743e82e9f6db6f63e92edfc235b1`. The [comparison](comparison.json) checks the original typed values, all 35 referenced evidence paths across the 34 groups and the five separately reviewed document digests. The matrix, review and referenced receipts retain their bytes. The plan, recovery and result documents changed since review.

| Binding | SHA-256 |
| --- | --- |
| Original product | `65295cd8730c9d84fab4461e099ef5c2732ab46793b8c95b41b7bd26c5314e54` |
| Current product at `941d3258d77cf9af2ddd186b59a708f33926c7d4` | `d2f9d9ea947231d82228c839180148b4a56cc651d0b979ff4616bdfc4eedfa7f` |
| Raw matrix | `63b735caf24cede8bd85c0e3ee7aa848f2b61d47d9b4264fd9b166cb03627c92` |
| Canonical matrix | `da3dfbc270e7480b3ad46d70978215e2c159e67e5794ade4c5a6f7d825ae1437` |
| Published review | `7fe406c8a2c2b41c3e371a4cbe2dd3680b4d82ea51b0f8e15e0abd5153ec3ee9` |

The gate hashes NUL-delimited Git tree entries outside the U9 feature directory. The comparison records both Git objects for every changed path under `delta` and each source-to-current difference under `projection_deltas`. It separately hashes workflow fixtures inside the excluded directory. Equal product fingerprints alone cannot authenticate those fixtures.

- **Server** uses [54dc721f](../uvicorn-dec16/regression.md) and the [4beb4562 freeze](../uvicorn-dec16/python-freeze.json). No subsequent backend, Compose, worker, probe or joined driver edit through 941d3258. The two freeze files, two Pub inputs and three workflows changed outside U9. Server index 5dd51d76, ARM64 manifest 8149a7ea and config 0663edfd are distinct. The scanner and joined replay agree on the config and nine layers. Preserve the rebuild differences and AMD64 limitation.
- **App and native** use [a78c1a74](../image-cache-dec16/result.md). Only two Android workflows changed outside U9 since then. The ordinary and supplemental projections agree on all 628 entries. The current checkout matches 620 unchanged inputs and the two manifests agree on eight synthetic substitutions. No original test source changed since the historical review. Flutter 3.50.3 and Dart 3.14.3 used lock `44747b0db4a1a98459c0e122ffc9412d056b91902634ada8620e76a1ee206ae6`. The SDK rewrote projected analyzer options during setup. The original tracked bytes were restored for analysis.
- **Android cohorts** use [a00c3acd](../maven-dec16/result.md), with no later product difference. The prior-build Maven fixture sits inside U9. Its three files and both consuming workflows have separate hashes in the comparison. [Job digests](log-digests.json) bind the two hosted batches and [the starting CI failure](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49817371119/job/153490144824). No job ran again for this measurement.

## Reading the member comparisons

For each of 313 historical IDs, character *n* in `groups[group].predicates[id]` corresponds to check *n* in `member_oracles[group][id]` in the immutable review, in order. Each old expected value was first verified against its original raw receipt. A current `=` means the corresponding typed value matched, `!` means it changed, and `?` means no directly comparable field was bound. Across 1,904 checks there were 1,664 matches, 143 changes and 97 unbound values. A changed duration, ID or digest can be expected. Neither equality nor a successful job transfers approval. Missing checks stay withheld even where narrative or test assertions support part of the behavior.

The [offline comparison](compare.py) reads the exact archive members indexed beside each archive, including every one of 962 files. The report's `sha256` keys are repository paths except for `matrix-dec16/`, relative to the evidence directory. The following table gives the source and remaining work for all 19 prior passing groups. Counts are historical members, not independent executions to sum across groups.

| Group | IDs | Current evidence and limit |
| --- | ---: | --- |
| G0/preconnection | 76 | [58 child cases](u0.json) with all sentinel counters zero, including the disabled Firebase control, and [six U6 and twelve U8 checks](refusals.json). The observer saw zero parent socket connects and Docker invocations. All 247 predicates match. |
| G0/positive-binds | 7 | [Regression archive](../uvicorn-dec16/regression.tar.gz) after/result.json and PG12/19 verbose logs cover all seven within the full suite. DDL targets verified, credential and provider counts zero. |
| G1/resolution | 2 | [Python graph](../uvicorn-dec16/graph.tar.gz) has 103 selections plus pip, pip check clean. [Mobile graph](../image-cache-dec16/local.tar.gz) has 239 locked packages plus the root. Offline enforcement passed. Rebuild the historical U1 set differences and online lock fields for the new graph. |
| G1/native-freeze | 5 | [Native fields](native.json) and [hosted inputs](../image-cache-dec16/hosted.json) show 177 release modules versus 178 previously, Android/iOS plugin counts 30/27, 52 Pod roots and 71 Pod entries. Both locks changed. Require complete current ABI, graph classification, plugin and tooling evidence. |
| G2/backend-suite | 52 | In regression.tar.gz the two after/ collection logs and two verbose runs contain the same 52 IDs on each database, zero skips or failures, 20 warnings each. No double counting of positive binds. |
| G2/api-wire-contract | 10 | Both candidate captures match the recorded raw hashes. The U1 comparator reproduces 9 OpenAPI, 1 response and 11 wire baseline deltas on each database. The response retains the exact workout date difference. The [comment test](../../../../../backend/app/api/api_v1/routers/tests/test_comments.py) checks histories 10–12, ordering and content. The joined journey uses other rows. Recapture the six-row collection and all three detail responses with IDs, status and full reviewed fields on PG19. |
| G3/flutter-suite | 65 | See the identity split below. Four aggregate predicates change. A new independent inventory must include the clear cases. |
| G3/android-release | 4 | Job 153434398697 built APK and AAB with one disposable signer and observed API 24 first, cold and Kakao cancellation. Digests, signer and run changed. Preserve missing bundle-manifest fields separately from APK metadata. |
| G3/ios-simulator | 3 | Job 153434398807 passed Debug compilation, 44 Mach-O images, iOS 15, both architectures and 26 plugin classes. Runner digest changed. The later mandatory admission failed. |
| G4/feed-uncertainty | 11 | Two ordinary and nine supplemental IDs. The unchanged [multipart fixture](../mobile-append/append_lost_reply_test.dart) asserts one receipt, pending.png bytes, dropped reply, PATCH/POST/GET order and retained selection. Its passing stream lacks six separately recorded receiver fields. Capture those values directly before rebinding. |
| G4/timer-retry | 4 | Two ordinary reentry/retry identities plus stale and disposed streams. All 36 predicates match by stream and ID. Physical alarm behavior remains open. |
| G5/synthetic-restore | 2 | Candidate data-result.json and matching source.json/forward.json hashes support both PG12 and PG19 restores. Synthetic size and privileges only. |
| G5/post-write-reconciliation | 1 | Same archive records the last acknowledged write, grant probe, two sequence changes and no unreconciled rows. All four predicates match. |
| G6/worker-acceptances | 33 | [Workers](../uvicorn-dec16/workers.tar.gz) g6-observations.json maps each intent to the receiver. 73 sends, 37 accepts, 33 distinct terminal acknowledgements, unchanged before/after counts. Minimum retry gaps were 60.4872 and 300.2989 seconds. New timings, acknowledgements and row set need review. Nine duplicate-acceptance cases and eight zero-accept exhaustions remain visible. |
| G6/worker-crash-drain | 12 | The same recovery object covers all 12 identities. Three envelope event positions changed across tasks. Per-task ordering matches for legacy, expired and invalid tasks. Preserve the actual interleaving, new IDs, elapsed time and state hash. [Independent worker findings](../uvicorn-dec16/worker-review.md). |
| G6/proxy-db-restart | 2 | exact-dev and exact-prod result.json show HTTP/TLS 200, timeout 504, fresh acknowledgements and cleanup. Bind actual service membership, ports and network inspection for each overlay. |
| G6/elk-restore-replay | 8 | [Joined archive](../uvicorn-dec16/joined.tar.gz) joined-exact-receipt.json shows snapshots, restores, target, rollback, refusals and ordinary search. Segment digest changed. Preserve the original [failed 404 control](../nginx-dec16/result.md). |
| G6/joined-startup | 6 | Same receipt shows PG ready in 3.741 s and nine services in 45.002 s under 120/240 s. Source, context and timings changed. Require the detailed service, mount, network, source and teardown observations in the reviewed shape. |
| G6/joined-client | 10 | Same journey verifies readback, worker, Kibana and all three intents. Media, task, request, destination and index values changed. Obtain the separately keyed receiver exit, rows and worker identity. |

### Flutter identities

[local.tar.gz](../image-cache-dec16/local.tar.gz) member `candidate/logs/tests` has 74 unique successes. Of these, 61 are ordinary historical IDs and 13 are new iOS clear tests. [expanded.tar.gz](../image-cache-dec16/expanded.tar.gz) member `regression/logs/supplement-u4` has all four other historical IDs, Apple, Kakao and two permission cases. The last two share a name and differ by suite. These two streams therefore contain 78 distinct IDs with zero failures and zero skips. The expanded archive's `regression/logs/ordinary` covers 15 workout cases, a separate fixture. No substitution of that stream or of the hosted Android console's 49 visible names.

The report records each stream hash, visible identities, success and skip counts. Matching uses the suite basename and full name within the reviewed stream. Timer prefixes select their stream. The historical ordinary discovery, execution, success count and entire list differ. Additional focused and feed/timer runs remain separate. Hidden runner events never add passing members.

## Two failures and thirteen blocked groups

The gate reads historical status labels. Current observations below explain why those decisions still stand. The table identifies the required evidence owner or next action for each group.

| Group | Status | Current observation and required action |
| --- | --- | --- |
| G1/all-latest | FAIL | graph.tar.gz strict-result.json and strict-pip.log record exit 1 for HTTPX 0.29.0. Firebase Admin 7.8.0 requires 0.28.1. Preserve that engineering pair. Require a supported published solve and independent graph review, including remaining [Pub constraints](../transitives/trial.json). |
| G3/analyzer | FAIL | local.tar.gz candidate/receipt.json records default exit 1 and 194 infos. Resolve the [contract conflicts](../analyzer/state-api/result.md) and rerun with tracked lint bytes. |
| G3/ios-signed-archive | BLOCKED | The 42-image iPhoneOS product was unsigned. Release owner must supply authorized provisioning and a verified signed archive. |
| G4/android-old-new | BLOCKED | The four [Android jobs](../maven-dec16/hosted.json) exercised synthetic API 30 emulators. Obtain physical prior/current same-signer trials including storage, workout, picker, permissions and restored UI. |
| G4/ios-old-new | BLOCKED | Require the equivalent signed physical iOS upgrade and recovery. The [U3 refusal](../image-cache-dec16/hosted.md) remains in force. Earlier U3 disposal is unconfirmed. |
| G4/real-oauth | BLOCKED | The four U4 supplemental fixtures do not contact providers. Require authorized email, Google, Kakao and Apple sign-in, refusal, interruption, retry and logout on both platforms. |
| G4/real-push | BLOCKED | Receiver counts stop at acceptance. Require sandbox FCM/APNs delivery, tap and logout suppression in foreground, background and terminated states. |
| G4/clear-logout-retry | BLOCKED | Require physical account erasure and re-entry, settings and workout retention, expiry and late-callback suppression. Keep [CPU admission](../cpu-dec16/result.md), [earlier failures](../isolated-dec16/result.md) and the 13 synthetic clear cases separate. |
| G4/identity-assurance | BLOCKED | Owner must establish the identity assurance scope and supply signed sandbox observations for each account path. |
| G5/representative-recovery | BLOCKED | Operations must supply size, write load, extensions, grants, topology, approved RPO, RTO and maximum write interruption. Measure both fences and reconciliation independently at representative scale. |
| G7/representative-load | BLOCKED | [Synthetic ABBA](../uvicorn-dec16/load.tar.gz) reconfirmed 600 measured requests per arm, zero errors and pooled p95 20.466 → 21.263 ms (+3.894%). Require matched staging hosts, data, workload and windows. Block above +10% p95 or +0.1 percentage points errors. |
| G7/advisories | BLOCKED | [ARM64 inventories](../uvicorn-dec16/regression.md) retain 61 High runtime and 2 Critical plus 86 High builder rows. Keep [nanopb notices](../mobile-dec12/graph-review.md), service images, other platforms, applicability and remediation open. The dated scanner and public queries supply no current clearance. |
| G7/old-client-backout | BLOCKED | Synthetic server transitions, SQLite and Android forward fixes cover parts only. Require both installed generations through the old API after writes, signed forward recovery and reconciled PG, queue and ELK data before reopening. |
| G7/operational-checklist | BLOCKED | Release and operations owners must close signing, provider, recovery, load, advisory and rollout/backout decisions in the [handoff](../../recovery.md). |
| auxiliary/usage-and-qualification | BLOCKED | Obtain actual consumer, invocation, environment, pins and generated-data regression, or evidence of nonuse plus explicit owner exclusion. No real files or notebooks used. |

### Android cohort chronology

At a78c1a74, GCM update 153434398646 succeeded. CBC update 153434398117 and forward jobs 153434399826 and 153434399323 failed before prior build completion. Preserve the 429s and skipped device steps. SQLite job 153434397953 covered four launches separately. At a00c3acd the changed prior-build path produced successful CBC/GCM updates 153471364794 and 153471364249 and forward fixes 153471364969 and 153471365570. The update jobs intentionally omit the forward-only step. Each update used one signer across 121 → 122 and ten process observations. Each forward job verified three APKs under one signer and UID, 121 → 122 → 123 → 123, downgrade refusal, create/edit and two repaired reads. See [observations and cleanup limits](../maven-dec16/result.md). These jobs establish neither physical outcomes nor a cause for the earlier failures.

## Re-entry

Start with a fresh independent candidate inventory and G0. Preserve the original pair and this comparison. Capture missing values in new receipts. Require per-member counts, no skips, exact graph and raw hashes, freshly reviewed predicates and independent publication evidence. Reassess all blocked inputs and both observed failures. No automatic carryover, waiver or PR while failing.

[Commands, controls and rollback](commands.md) · [Scoped review record](reviews.md)
