# Worker delivery and restart checks

The [204 indexed inputs and observations](workers-members.json) in [workers.tar.gz](workers.tar.gz) cover 467fa18ce45b7154d13f50827826038b4e1f396e on Linux ARM64. The measured API and worker image was sha256:12984cc88dee8b86c8c70f70973bfe9ff87c968d2057e8331863d4a0ca496d5c. Each of ten run-owned fixtures verified the staged file inventory and selected the measured image before startup. A separate observer recorded live IDs and cleanup for all ten. Each case ran its guard probes and baseline. All receivers used synthetic destinations.

| Delivery table | Recorded POSTs | Recorded accepts |
|---|---:|---:|
| Basic | 25 | 13 |
| Expanded, 33 intents | 73 | 37 |

The tables overlap. They are separate executions. The expanded run covers workout, comment and mention. It includes 66 initial duplicates and 33 terminal redeliveries. The fixture checked the slots, POSTs and accepts after redelivery, retry spacing and longer delays. The aggregate pending counters ended at zero. In the dev and prod crash fixtures, ambiguous acceptance yielded two POSTs and two accepts per fixture. A stall before the effect yielded one and one. Both outcomes conform to the [delivery decision](../../../supero-stack-upgrade/u5-delivery-decision.md). Exhaustion can still miss a push. These are receiver observations only.

Both U7 process overlays passed the restart, worker replacement, busy drain, proxy, store and admission checks. Each timed-out admission returned 503 with zero view changes. Each busy drain processed five tasks. The separate backlog run ended with three zero counters. The Redis backout control retained the failed unconverted start (exit 1), exercised conversion and verified the queued legacy job on the restored predecessor. The backup digest describes an RDB file and the preservation digest describes a queued value.

Run `bash runtime.sh` after generating the measured image and synthetic projection. Its component commands are `python3 -B worker_ids.py`, `python3 -B worker.py PROJECTION REVISION`, `python3 -B worker-extra.py`, `python3 -B overlay.py dev`, `python3 -B overlay.py prod` and `python3 -B reconcile.py`. All completed with exit 0. The worker drivers repeat U6/U8 guard negatives and obtain fresh project tokens. The expanded matrix, synthetic credentials, Redis backout, transport guard, broker and acknowledgement failure cases are indexed with the raw observations. No live push, device, operating service or field acceptance is implied.

## Earlier evidence corrections

Independent session /root/g7_evidence rechecked 9f8c10e18e4501715cc3ef9dcb66b9e1ec0bced6. Both low findings on the rebuild comparison and lookup receipts were resolved. Scoped PASS 100/100 (30/25/20/15/10). No new finding. The Critical/High, integration and release gates were outside that decision. Read-only Git, shell, Python, archive and hash checks without live network, runtime, DB, scanner, CI or publication verification.

| Corrected input | SHA-256 |
|---|---|
| result.md | 0765069225c50a5b9ffe52db13b5f54cadcd2504b45af2f719bf94e5699bd654 |
| nanopb-global.json | 7eae740b542b71ac750b071c2c3f40095934ee0bf7b5a55cb73f7f754204e43d |
| evidence-review.md | 7b61cc1c8bb6c43d61babd01747e3edc194e47142b153997d7dfbc0b8d52219d |
| global.log | fe5eebf38973b335d624acd411f3a95671154b5a1f66567454a56644f9dd61ab |
| Each raw response | 023bc67c5a6eb30fda1239b047c401148787d621562719a8e22382b52f729376 |
