# Independent U5 implementation review

**Approved for completion of the implementation phase. No unresolved blocker.** Session `/root/u5_plan_validation` reviewed commit `2f46306fd7db1e4eb7b282d4f42b23eaffed8c0b` for issue #10. The product and test-driver revision is `7968b187460fa6959ec9eeae9076c24b490dd952`, descended from U4 merge `5052a8a1979d1bfe7104181bef20de2a05f048eb`. This verdict applies to U5's isolated asynchronous delivery paths. The actual draft PR still requires independent review.

## Findings

1. **B1 closed.** The corrected Redis startup command checks manifest-to-segment and segment-to-manifest correspondence, file types and symlinks before starting the server. In a fresh independent rehearsal, the previous command admitted a partial copy and omitted queued ID `166ca083-77f7-4797-919f-b9717e18d8ff`. The corrected command exited 1 on that copy and on a dangling-link fixture. The incremental file retained its SHA-256 `59ab61ad56aa1ce0576b88bb56e58134965fbea9cc18110b11bbea996e08ba00`. An intact copy produced a direct ACK for the same ID. A separate author run reproduced each outcome with a different pending ID. [Initial finding at 0aa004bd](https://github.com/TaikoYamaguchi/sdb_trainer/blob/0aa004bd/docs/features/supero-stack-upgrade-u5/implementation-review.md) · [Independent corrected cutover receipt](evidence/independent/corrected-backout.json)
2. **Low residual risk.** A user-table share lock spans the bounded provider exchange. Unrelated registration or profile updates may wait. The contention, healthy-backlog and overlay cases qualify the measured single-consumer fixture. Loaded multiworker capacity remains unmeasured.

## Checks and evidence

- I recomputed the hashes of all 12 files in the current product manifest, checked ancestry, compared the reviewed product bytes against the integrated commit, and verified all 21 individual hashes in the earlier independent replay index. The earlier replay used the same backend sender, transaction and worker bytes. The corrected Redis command has its own independent cutover receipt.
- Five fresh guarded project receipts identify the exact corrected product revision. Each records 58 negative G0 checks with zero forbidden effects, six passing positive G0 checks, 50 passing backend tests, zero command failures and verified absence of owned resources after cleanup. The runner used Python 3.15.2 on Linux arm64.
- I recomputed actual POSTs, receiver accepts, intervals and terminal states for all 12 matrix cases. Ordinary success produced one accept. A first conclusive rejection followed by success produced one accept. A lost reply after acceptance produced two. A lost reply with zero first accepts produced one. The three exhaustion cases recorded three accepts and unknown, zero accepts and unknown, and zero accepts and failed. No intent exceeded three POSTs. All measured retries honored the 60-second and 300-second minima. The receiver recorded a longer provider-requested delay and delayed-send recovery after worker death. Twenty-four competing messages and twelve post-terminal deliveries left zero ready, unacked and index entries. A separate generated test identity made two OAuth requests and exactly one FCM POST for an HTTP 401.
- The HTTP history/comment/mention producers commit their outbox records atomically. The receive-gap tests correlate each already-published intent to a lost initial envelope, a scanner replacement, a direct ACK and a single acceptance. The edge cases cover commit failure, hidden history, contention, hard child timeout, durable success before process death, and a permanent rejection after a previous unknown. Cleared or disputed installation ownership holds the original intent. Authenticated exclusive registration can resume it.
- All four developer and production overlay receipts show the old Docker process identities gone, a new boot-specific consumption result, one ACK for the original ID and zero final broker counts. Readiness took 2.15–2.41 seconds. Recovery after an ambiguous accepted send took at most 61.76 seconds and produced two accepts. The pre-effect stall cases ended within 1.18 seconds with one accept. The configured production restart policy restarted once per fault. The developer fixture required manual restart.
- A fenced pre-cutover RDB, verified synchronous AOF rewrite and new-volume old-broker restore retained the original legacy task. The old registry rejected both new task names. The product drain emptied ready, unacked and delayed work and the old-worker handoff preserved all three database intent histories. The legacy example, JSON encoding, task result and ACK have a separate positive control.

| Reviewed artifact | SHA-256 |
|---|---|
| U5 spec | `32ee7b555daf83b0134791cb0d349b34e6ef203a523ebe9311a2aab9f03fa9ff` |
| U5 plan | `02fc637d11f5a468614ec177f1f95ac632e971abb601885c1941570aaff103a5` |
| Delivery decision | `03b864ff00d956ec5b47da9be85ec9cb988728e2d836af76575215104d6a71ae` |
| Result | `ed13d09f2295db3ed95c7685aaba1ef0f189ce6512db999f71decfb065db7096` |
| Runtime and product hash manifest | `c9c2170f9aa366f21859e8713bcc98bc1996d2d4fab87c5e3e7fee1268d7d334` |
| Overlay receipt | `ac9aa93a3c5dfddfdea156e60f0f63380a412e4edd98420f76e0220a52a20dc2` |
| Corrected candidate cutover | `f26cd9bec36f2faca7701410b4c72d5f97e9c75bbb919ae479522b6c2c68dfe6` |
| Independent corrected cutover | `8e15531278ece7a861f13c207d70d3f40976bfa27f2b1cc450d8b8f12df0a824` |
| Earlier independent replay index | `1c6a9c237fc86a2b8cc82dafd7c2a80106f03e8a97913bee6950f8f222c7c4c2` |
| Corrected Compose source | `0590cbdb5dfee2e96215ac76a9c7f5f56d429250d6d0447339506404510e763d` |
| Cutover test driver | `4589aed6dd2c9c602049edb274732f82a6e8d34524d40a3a9f08bf1e37e78b71` |

## Assessment

| Dimension | Earned | Reason |
|---|---:|---|
| Correctness | 29/30 | The measured product paths meet the capped-send, terminal-state and preservation contracts. The registry-wide lock can delay unrelated writes during a send. |
| Contracts | 25/25 | HTTP, queue, JSON, producer/recipient, lifetime reservation and old-worker boundaries match the approved artifacts. |
| Failure handling | 20/20 | Direct observations cover uncertain acceptance, restart, lost reservation, suppression, exhaustion and ambiguous persistence rejection. |
| Testability | 14/15 | Direct receiver, ACK, timestamp and process-ID evidence covers the agreed fixture. The contention/backlog cases have limited concurrency coverage. |
| Scope | 10/10 | Work stays within the isolated U5 candidate and preserves later phase and merge dependencies. |

**Score 98/100.** This independent gate inspected source, commands and raw receipts. The independent runtime replay and corrected backout were executed in the separate session identified by the replay index. No new runtime or operational access was used in this formal review. Production identity grants, live Firebase acceptance, device display, deployed persistence, abrupt host/storage loss, production load and rollout remain unverified. U6 continues to depend on actual reviewed U5 merge.
