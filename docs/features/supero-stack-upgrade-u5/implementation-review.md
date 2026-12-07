# Independent U5 implementation review

**Approved for completion of the implementation phase. No unresolved blocker.** Session `/root/u5_plan_validation` reviewed commit `d3200ff7c752b4a4ce858c219f9cb557f5913b27` for issue #10. The product and test-driver revision is `131b58b9c02573f60d02f600e577e56a9346f3ad`, descended from U4 merge `5052a8a1979d1bfe7104181bef20de2a05f048eb`. This verdict applies to U5's isolated asynchronous delivery paths. The actual draft PR still requires independent review.

## Findings

1. **High-severity torn-tail finding closed.** With a valid manifest but an incomplete last queue command, the previous setting shortened a 2,736-byte incremental file to 1,961 bytes and lost pending ID `7553863f-00b1-4b4a-b0d1-d9ff7e86cf20`. The new `--aof-load-truncated no` command exited 1 on that copy and retained SHA-256 `c5e766153ebb1087dce5e5619ea9efd4ffdaa8998385db8d5475fe2272622fad`. The intact copy returned and acknowledged that ID. The fresh candidate and independent runs used different IDs and produced the same result. A stale copy ending exactly at a command boundary still requires the external checksums and IDs from the fenced source. [Branch finding](https://github.com/TaikoYamaguchi/sdb_trainer/blob/1cdf3548b5a39b6f2a31f3190924e9ac80bed5b5/docs/features/supero-stack-upgrade-u5/final-branch-review.md) · [Independent torn-tail replay](evidence/independent/torn-backout.json)
2. **Earlier manifest finding remains closed.** The corrected Redis startup command checks manifest-to-segment and segment-to-manifest correspondence, file types and symlinks before starting the server. In the earlier independent rehearsal, the original command admitted a partial copy and omitted queued ID `166ca083-77f7-4797-919f-b9717e18d8ff`. The corrected command exited 1 on that copy and on a dangling-link fixture. The incremental file retained its SHA-256 `59ab61ad56aa1ce0576b88bb56e58134965fbea9cc18110b11bbea996e08ba00`. An intact copy produced a direct ACK for the same ID. A separate author run reproduced each outcome with a different pending ID. [Initial finding at 0aa004bd](https://github.com/TaikoYamaguchi/sdb_trainer/blob/0aa004bd/docs/features/supero-stack-upgrade-u5/implementation-review.md) · [Independent corrected cutover receipt](evidence/independent/corrected-backout.json)
3. **Low residual risk.** A user-table share lock spans the bounded provider exchange. Unrelated registration or profile updates may wait. The contention, healthy-backlog and overlay cases qualify the measured single-consumer fixture. Loaded multiworker capacity remains unmeasured.

## Checks and evidence

- I recomputed the hashes of all 12 files in the current product manifest, checked ancestry, compared the reviewed product bytes against the integrated commit, and verified all 21 individual hashes in the earlier independent replay index. The earlier replay used the same backend sender, transaction and worker bytes. The corrected Redis command has its own independent cutover receipt.
- Five fresh guarded project receipts identify the exact corrected product revision. Each records 58 negative G0 checks with zero forbidden effects, six passing positive G0 checks, 50 passing backend tests, zero command failures and verified absence of owned resources after cleanup. The runner used Python 3.15.2 on Linux arm64.
- I recomputed actual POSTs, receiver accepts, intervals and terminal states for all 12 matrix cases. Ordinary success produced one accept. A first conclusive rejection followed by success produced one accept. A lost reply after acceptance produced two. A lost reply with zero first accepts produced one. The three exhaustion cases recorded three accepts and unknown, zero accepts and unknown, and zero accepts and failed. No intent exceeded three POSTs. All measured retries honored the 60-second and 300-second minima at the receiver and in UTC database observation-to-next-reservation timestamps. The smallest second-slot database and receiver intervals were 60.266 and 60.981 seconds. Third-slot minima were 301.445 and 301.556 seconds respectively. The receiver recorded a longer provider-requested delay and delayed-send recovery after worker death. Twenty-four competing messages and twelve post-terminal deliveries left zero ready, unacked and index entries. A separate generated test identity made two OAuth requests and exactly one FCM POST for an HTTP 401.
- The HTTP history/comment/mention producers commit their outbox records atomically. The receive-gap tests correlate each already-published intent to a lost initial envelope, a scanner replacement, a direct ACK and a single acceptance. The edge cases cover commit failure, hidden history, contention, hard child timeout, durable success before process death, and a permanent rejection after a previous unknown. Cleared or disputed installation ownership holds the original intent. Authenticated exclusive registration can resume it.
- All four developer and production overlay receipts show the old Docker process identities gone, a new boot-specific consumption result, one ACK for the original ID and zero final broker counts. Readiness took 1.66–2.48 seconds. Recovery after an ambiguous accepted send took at most 62.67 seconds and produced two accepts. The pre-effect stall cases ended within 1.17 seconds with one accept. The configured production restart policy restarted once per fault. The developer fixture required manual restart.
- A fenced pre-cutover RDB, verified synchronous AOF rewrite and new-volume old-broker restore retained the original legacy task. The old registry rejected both new task names. The product drain emptied ready, unacked and delayed work and the old-worker handoff preserved all three database intent histories. The legacy example, JSON encoding, task result and ACK have a separate positive control.

| Reviewed artifact | SHA-256 |
|---|---|
| U5 spec | `32ee7b555daf83b0134791cb0d349b34e6ef203a523ebe9311a2aab9f03fa9ff` |
| U5 plan | `02fc637d11f5a468614ec177f1f95ac632e971abb601885c1941570aaff103a5` |
| Delivery decision | `03b864ff00d956ec5b47da9be85ec9cb988728e2d836af76575215104d6a71ae` |
| Result | `da7f70d52d751320193185002e882d0f5e25dcf094e797c0f5fd2694f9966cd3` |
| Runtime and product hash manifest | `f9b89042e1a148a45a6b8ed21bc01d3e0cda32d4ed1716bbe4122bb3f39abfda` |
| Overlay receipt | `40ae105136816e06eb1d3f120140a2552e3313e8bc55aa16ff6642b355dbbc0b` |
| Corrected candidate cutover | `5a658646b6925b0b4d4f56b39f7aedd62f677fd7b23d60ce5aa476b358a9218c` |
| Receiver matrix | `11c22102b87e7b8a8f64d98427b061972cf138e8f33846705e1536a11f0c40e9` |
| Independent torn-tail cutover | `8a3f31c4d9068390a5c7fa5baee097e10a43adc510d595f0df1c9bd1b4bffa03` |
| Earlier independent manifest cutover | `8e15531278ece7a861f13c207d70d3f40976bfa27f2b1cc450d8b8f12df0a824` |
| Earlier independent replay index | `1c6a9c237fc86a2b8cc82dafd7c2a80106f03e8a97913bee6950f8f222c7c4c2` |
| Corrected Compose source | `8e612519a9fc0f30bd6214883572d893ad1ac438dceca6f301e8f9c05b374914` |
| Cutover test driver | `84b1c2c74b1f90b4381d8f28a48113f5ea14cb3fd1cb368dbd118a021cf97b24` |

## Assessment

| Dimension | Earned | Reason |
|---|---:|---|
| Correctness | 29/30 | The measured product paths meet the capped-send, terminal-state and preservation contracts. The registry-wide lock can delay unrelated writes during a send. |
| Contracts | 25/25 | HTTP, queue, JSON, producer/recipient, lifetime reservation and old-worker boundaries match the approved artifacts. |
| Failure handling | 20/20 | Direct observations cover uncertain acceptance, restart, lost reservation, suppression, exhaustion and ambiguous persistence rejection. |
| Testability | 14/15 | Direct receiver, ACK, timestamp and process-ID evidence covers the agreed fixture. The contention/backlog cases have limited concurrency coverage. |
| Scope | 10/10 | Work stays within the isolated U5 candidate and preserves later phase and merge dependencies. |

**Score 98/100.** This independent gate inspected source, commands and raw receipts. The independent runtime replay and corrected backout were executed in the separate session identified by the replay index. No new runtime or operational access was used in this formal review. Production identity grants, live Firebase acceptance, device display, deployed persistence, abrupt host/storage loss, production load and rollout remain unverified. U6 continues to depend on actual reviewed U5 merge.
