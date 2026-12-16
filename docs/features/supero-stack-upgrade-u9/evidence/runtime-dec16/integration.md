# Integrated runtime replay

## Independent worker correction

Reviewer `/root/runtime_workers` independently rechecked 4f67eec667b46d7412432ff7dd5ed035ca538152. Scoped PASS 100/100 with no additional findings, deductions or scoped blockers. Archive and binding earned 25/25, G6 samples and slots 30/30, overlays 25/25 and rollback and limits 20/20. The unchanged raw matrix confirmed four intents per producer and the acceptance before worker death on intent 12. [Workers](workers.md) SHA-256 9d8485c51425e5468f0780eb10246f07d4f58b2a07cf9239b064303839965439 and [first report](worker-review.md) SHA-256 58187d2040876c65d71b074b678bdc37a6af6958fce24cf768e30d4600b63f4a were verified by read-only Git, archive and scratch inspection. No live rerun or external writes. This review excludes joined, load, publication and operational qualification.

## Nine services

The ordinary build used dadd1fd78577f9d4e2e015b1a7797dc67cf52181 with staged backend digest 591a5efab4a88595720b57d5dc289e60cfc86443c9fcfede4e192eea376d69ce. It recorded three receiver accepts and 14 documents on target and rollback. Its image build alone cannot establish which manifest was live. The subsequent pinned run loaded the [measured archive](result.md) and verified its config, nine DiffIDs and installed distribution inventory. Both runs used distinct projects on a private ARM64 Colima profile. The image acquisition log belongs to the first use of this profile during the rejected trial. Reuse required prior owned teardown, VM shutdown and empty engine checks. The earlier results are kept separate in [drivers.tar.gz](drivers.tar.gz).

[Validation commands and exclusions](commands.md) · [Recovery procedure](../../recovery.md) · [Fresh client review](replay-review.md)

The [joined receipts](joined.tar.gz) and [member hashes](joined-members.json) bind both runs to the same source, probe hashes and staged context. The pinned run observed API and worker on manifest 2cd78a22bf7af62df06a6abfe53d106ccf35fe909ed80f3fa0ce7df535afaa46. The nine healthy services shared one internal network, with no privileged containers or host port bindings. Media/search and notification probes exited 0. The three accepted receiver entries matched the workout, comment and mention destinations. The Elasticsearch exercise restored the 8.14.3 baseline, passed through 8.19.26, tested failures and restart on 9.5.7 and retained 14 documents on both target and rollback. API and worker cleanup was ownership checked. The pinned and load runs each recorded empty containers and volumes and only default networks before and after. The private VM stopped.

## Matched workload

The [request rows](load.tar.gz) and [index](load-members.json) cover four PG19 runs on the same private VM, in full, slim, slim, full order. Each leg ran alone. Two clients each scheduled 200 requests at ten requests per second on container loopback. The sequence alternated workout read, workout update, history and health. The first 50 per client warmed the service. All four legs began and ended with the same two synthetic rows. The nearest-rank p95 covers 300 measured requests per leg and 600 per image when pooled.

| Metric | Full control | Slim candidate | Candidate change |
| --- | ---: | ---: | ---: |
| First pair p95 | 20.002 ms | 21.402 ms | +6.999% |
| Second pair p95 | 20.655 ms | 19.375 ms | −6.197% |
| Pooled p95 | 20.406 ms | 20.541 ms | +0.662% |
| Measured errors | 0 / 600 | 0 / 600 | 0 pp |
| Warmup errors | 0 / 200 | 0 / 200 | 0 pp |

Maximum dispatch lag was 11.678 ms. The local sample stayed within the 10% and 0.1 percentage point limits. The pairs moved in opposite directions. Preserve both the slower first pair and the [previous +7.692% result](../g7-dec16/integration.md). This test cannot establish causality or representative staging performance.

## Release limits

The [runtime and builder findings](result.md) remain open, including the bundled Python declaration. The two nanopb notices are separate. Strict G1 and the default G3 analyzer fail. The signed iOS archive, both device cohorts, clear/logout/retry, identity, real test OAuth and push, representative load, operational backout and checklist, G5 recovery and auxiliary decision still lack qualifying evidence. G5 needs scale, extensions, privileges, approved loss, recovery and write-pause limits and a representative independently reviewed recovery. Auxiliary work requires an actual contract, environment, pins and synthetic regression or documented nonuse and explicit exclusion. No waiver, release or Draft PR.
