# Independent U5 implementation review

**Changes required. One blocking persistence finding.** Session `/root/u5_plan_validation` reviewed commit `d0e9387ed0527d9088551498b341cd881608763e` against U4 merge `5052a8a1979d1bfe7104181bef20de2a05f048eb`, issue #10, the approved U5 artifacts and the phase 7 prompt. The product bytes are identical to `e89b1c16419fe5653459b7c930527dd95db6a1d8`.

## Findings

1. **B1, blocking. Partial AOF metadata can admit a stale queue.** In the Redis entrypoint, `docker-compose.yml` lines 24–32 check that each file named by the manifest exists. They never enumerate segment files inside `/data/appendonlydir` to verify the reverse direction. A copied manifest that ends cleanly after its base record can pass with its later incremental file still present on the volume. The file containing post-rewrite queue writes is then outside Redis's replay list. Such a discrepancy must fence startup under step 6 of the plan. The first-boot rehearsal currently tests RDB-only rejection and a complete successful rewrite and restart. Add a test-owned interrupted-copy case preserving an incremental segment with a new pending ID while omitting its manifest record. Require startup rejection before traffic and retention of the segment. Check both directions of the manifest/directory mapping and retain the clean restart/ACK control. This finding concerns deterministic input to startup. It does not require a production host or storage-failure simulation.
2. **Qualification limit.** `notification_delivery.py` holds a user-table share lock across a bounded provider request. Unrelated writes can wait while that request completes. Existing contention and backlog fixtures exercise a single-consumer configuration. They do not establish production capacity or behavior with independently addressed multiworker health probes.

## Product and verification evidence

- Checked the three HTTP producer paths through middleware commit/rollback and the outbox tables. The worker's PostgreSQL locks protect reservation, destination resolution and outcome recording. The scanner again selects published, incomplete rows. Token registration releases a hold only after checking exclusive ownership.
- The receiver observed acceptance counts 1, 1, 2, 1, 3, 0 and 0 on the ordinary, retry and exhaustion rows in the independent matrix. All three lost-acknowledgment sends ended in an unknown state. Three conclusive rejections ended in failure. The 12-case replay also covered permanent failure, 401, redirect, provider delay and delayed POST plus worker death. The cap applies to actual HTTP requests. Credential refresh and FCM are separate calls. Verified stored hashes for all 21 independent replay artifacts.
- Reviewed the product boundary, edge, envelope, drain and overlay drivers and receipts. The source owner change, rollback, visibility/expiry, child timeout, post-commit death and lost-pop cases each exercise a real application entry point or worker boundary. All four overlay records have one direct ACK for the original ID, zero ready/unacked/index counts and disjoint pre/post Docker process identities. Readiness was 1.88–2.40 seconds. The dead-parent cases reached accepted state within 62.76 seconds. The stalled-parent cases had one effect after replacement and finished within 1.18 seconds.
- The independently replayed successful backout retained one old-format task ID and payload through the candidate AOF rewrite and legacy restore. The separate product drain retained the three database histories through old-worker handoff. Neither test exercises B1.
- The current product-byte manifest names 12 files. Recomputed every hash. The runtime evidence covers 58 G0 rejections, six positive G0 tests, a clean dependency check and 50 backend tests in a guarded Linux arm64 fixture. The separate transport guard rejected six destinations. Verified task and artifact hashes, diffed the product revision against the review target, checked the PlaySpec prompt and read the committed per-ID evidence. This review session did not run new containers or contact a provider. The referenced independent runtime session is identified in its replay index.

| Evaluated artifact | SHA-256 |
|---|---|
| U5 spec | `32ee7b555daf83b0134791cb0d349b34e6ef203a523ebe9311a2aab9f03fa9ff` |
| U5 plan | `02fc637d11f5a468614ec177f1f95ac632e971abb601885c1941570aaff103a5` |
| Delivery decision | `03b864ff00d956ec5b47da9be85ec9cb988728e2d836af76575215104d6a71ae` |
| Result | `6e06df8c68c90cfae184d4d3eedd3bbb33691fee3f3ef32624b680079d0dc76e` |
| Runtime manifest | `5eef0b28ed87ed72aab696e3d0106661bbe74e938abcf6d378865d8af732754b` |
| Overlay receipt | `70e33b26ad1058c43c4e2291d5b500ce6b3327000fedbbfaa37f2866ebcd9078` |
| Independent replay index | `1c6a9c237fc86a2b8cc82dafd7c2a80106f03e8a97913bee6950f8f222c7c4c2` |

## Assessment

| Dimension | Earned | Reason |
|---|---:|---|
| Correctness | 27/30 | Sender and producer contracts hold on measured paths. B1 admits stale persisted data. |
| Contracts | 23/25 | Existing API and task formats are preserved. Ambiguous storage is required to remain fenced. |
| Failure handling | 17/20 | The orphan timing, backoff, receive gap and watchdog paths have direct receipts. Incomplete AOF metadata can evade detection. |
| Testability | 14/15 | The independent recordings cover sender and worker outcomes. The damaged-manifest negative case is absent. |
| Scope | 10/10 | The change and evidence remain within isolated U5 scope. |

**Score 91/100.** Correct B1 and independently re-review the changed revision and qualification artifacts before advancing. U6, live provider acceptance, deployed capacity, actual rollout and a reviewed draft PR remain outside this verdict.
