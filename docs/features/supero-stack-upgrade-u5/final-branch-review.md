# U5 independent final branch re-review

**Pass for the scoped final branch review.** The corrected Redis startup refused the torn last AOF command and preserved the damaged bytes in two separately owned fixtures. The previous high-severity finding is closed. No unresolved blocker remains for this phase. The actual draft PR requires a separate review.

Reviewer session `/root/u5_branch_review` reviewed mono-spec task `supero-stack-upgrade-u5` at `3bd00d4a2706c945a0af514bc03caef591c65819`. The fetched `origin/master` and merge base are both `5052a8a1979d1bfe7104181bef20de2a05f048eb`. All 12 changed product, Compose and backend test files match measured product commit `131b58b9c02573f60d02f600e577e56a9346f3ad`. I used the issue’s delivery decision, spec, plan, phase prompt and the raw evidence. [Issue #10](https://github.com/TaikoYamaguchi/sdb_trainer/issues/10)

## Findings

**High, closed — loss of a queued task on torn-tail recovery.** Against the earlier reviewed product, the sole runtime change adds `--aof-load-truncated no` to the pinned Redis command. The driver copies an intact, listed incremental segment and cuts it inside the final queue write. It checks a copy under each startup command and exercises the corresponding intact sibling. In each run the old command rewrote 2,736 bytes to 1,961 and served an empty ready queue. The corrected command exited 1 without becoming ready and retained the damaged segment’s SHA-256. The intact sibling delivered the exact pending ID, returned `test task returns incremental queue`, acknowledged the delivery and drained the queue. [Original finding](https://github.com/TaikoYamaguchi/sdb_trainer/blob/1cdf3548b5a39b6f2a31f3190924e9ac80bed5b5/docs/features/supero-stack-upgrade-u5/final-branch-review.md) · [Compose command](../../../docker-compose.yml#L48) · [Backout driver](evidence/product_backout.py)

| Fixture | Pending ID recovered from intact sibling | SHA-256 of torn segment before and after refusal |
|---|---|---|
| Candidate | `29f50117-f76f-4bf1-98af-181146941689` | `6a94edb5012e19299fd487b0ea4690187a453152c2ec944cb9f76c419046e819` |
| Independent | `7553863f-00b1-4b4a-b0d1-d9ff7e86cf20` | `c5e766153ebb1087dce5e5619ea9efd4ffdaa8998385db8d5475fe2272622fad` |

The original segment in each fixture was 2,993 bytes. Both runs also recorded refusal for the unconverted RDB, unlisted segment and dangling link, successful old-format restoration, rejection of both candidate-only tasks by the old worker, and owned-resource cleanup. The recovery procedure retains an external expected-ID and checksum comparison for a stale copy that ends on a valid command boundary. [Candidate receipt](evidence/candidate-backout.json) · [Independent receipt](evidence/independent/torn-backout.json) · [Cutover procedure](result.md#cutover-and-backout)

## Remaining branch scope

- **Entry, commit and eligibility.** I compared the three real producers, request middleware, reservation and send transactions, sender and worker to their previously reviewed bytes. The source paths retain the event and intended recipient in one database transaction, check eligibility and ownership under lock, reserve a numbered slot durably, and read its current state before sending. The candidate receipts show a rollback retaining before/after counts of 5 comments and 5 intents. The cleared original recipient resumed on authenticated registration and received one acceptance. The reassigned and expired cases received zero. [Producer traces](evidence/candidate-producer-boundaries.json) · [Rollback and crash receipts](evidence/candidate-edge-cases.json)
- **Receiver counts.** I recounted every POST and acceptance for the 12 candidate rows. Ordinary success, known rejection then success, lost reply after acceptance then success, and lost reply before acceptance then success produced 1/1, 2/1, 2/2 and 2/1 POSTs/accepts. The exhausted rows yielded 3/3 unknown, 3/0 unknown and 3/0 failed. No row exceeded three slots. Second and third POST intervals were at least 60.98 and 301.55 seconds. The longer provider delay measured 66.94 seconds, and the delayed-send worker-death case measured 64.93 seconds. The trace includes 24 competing envelopes and 12 post-terminal duplicates, ending at 0/0/0 ready/unacked/index. The credential test recorded two OAuth POSTs and one FCM POST on a 401. [Matrix](evidence/candidate-matrix.json) · [Credential transport](evidence/candidate-credential.json)
- **Recovery, clear and compatibility.** Each producer lost its first envelope before reservation. Each distinct scanner replacement recorded one slot, one acceptance and a direct ACK with empty broker indices. Each post-terminal duplicate returned inactive. The separate completed-scanner observations record zero publications after those ACKs on identical scanner code. The example API returned HTTP 200 and its original worker result. The expired delivery skipped its body, the invalid version failed, and all three original deliveries were acknowledged. Both process-failure modes in both overlays fenced the old processes and recovered with the original delivery ACK, 1.66–2.48 seconds to readiness and a maximum 62.67 seconds to terminal recovery after readiness. The drain cleared ready/unacked/index from 1/1/1 to 0/0/0 and preserved all three intent histories through legacy handoff. [Recovery](evidence/candidate-producer-boundaries.json) · [Completed scanner passes](https://github.com/TaikoYamaguchi/sdb_trainer/issues/10#issuecomment-7470187640) · [Envelope traces](evidence/candidate-envelopes.json) · [Worker overlays](evidence/candidate-overlays.json) · [Drain](evidence/candidate-drain.json) · [Handoff](evidence/candidate-drained-legacy.json)
- **Verification and scope.** All five fresh fixture manifests bind the corrected product and the same strict Redis command projection. Each records 58 negative checks with zero forbidden effects, six positive checks, 50 passing backend tests, passing pip check and verified cleanup. The six transport-target negatives record zero calls. I recomputed all 12 product and 21 historical replay-index digests, parsed the 42 changed Python and 38 JSON files, and ran the CRLF-aware Git diff check. The 93 changed paths are confined to the backend, its Compose configuration and U5 evidence and documents. Keeping the reservation and response transactions separate preserves the crash semantics that the receiver traces exercise. [Runtime](evidence/candidate-runtime.json) · [Transport guard](evidence/independent/transport-guard.json) · [Historical replay index](evidence/independent/index.json)

## Reviewed SHA-256 values

| Artifact | SHA-256 |
|---|---|
| Delivery decision | `03b864ff00d956ec5b47da9be85ec9cb988728e2d836af76575215104d6a71ae` |
| Spec | `32ee7b555daf83b0134791cb0d349b34e6ef203a523ebe9311a2aab9f03fa9ff` |
| Plan | `02fc637d11f5a468614ec177f1f95ac632e971abb601885c1941570aaff103a5` |
| Result | `da7f70d52d751320193185002e882d0f5e25dcf094e797c0f5fd2694f9966cd3` |
| Compose | `8e612519a9fc0f30bd6214883572d893ad1ac438dceca6f301e8f9c05b374914` |
| Backout driver | `84b1c2c74b1f90b4381d8f28a48113f5ea14cb3fd1cb368dbd118a021cf97b24` |
| Corrected runtime | `f9b89042e1a148a45a6b8ed21bc01d3e0cda32d4ed1716bbe4122bb3f39abfda` |
| Receiver matrix | `11c22102b87e7b8a8f64d98427b061972cf138e8f33846705e1536a11f0c40e9` |
| Worker overlays | `40ae105136816e06eb1d3f120140a2552e3313e8bc55aa16ff6642b355dbbc0b` |
| Candidate backout | `5a658646b6925b0b4d4f56b39f7aedd62f677fd7b23d60ce5aa476b358a9218c` |
| Independent torn-tail backout | `8a3f31c4d9068390a5c7fa5baee097e10a43adc510d595f0df1c9bd1b4bffa03` |
| Implementation re-review | `82f1f42aa8de81710a604a5467fad6cd18c843a8899bc15823141378f159d4c7` |
| Focused-test re-review | `842461b1ae9688196fa66967fff7e14f29a92e3cbf470d00c9709c176ee3a582` |

## Assessment and verification limits

**99/100.** The scope, product hashes and externally observed outcomes satisfy this branch review. The one-point deduction reflects reliance on retained runtime traces. I independently inspected the code, driver and raw receipts in this session. The separate fixture owners executed the integration runs. The PlaySpec phase has no numeric approval threshold.

Qualification covers the isolated Linux arm64 async paths and the specified recovery failures. Live Firebase acceptance, device display, sustained multiworker load, production storage and host-loss recovery remain unverified. Full G6 and U9 remain open. U6 depends on an actual reviewed U5 merge.
