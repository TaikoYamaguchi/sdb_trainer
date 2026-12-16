# U5 receiver counts and process behavior

[Worker receipts](workers.tar.gz) · [Member hashes](workers-members.json) · [Count reconciliation and drivers](drivers.tar.gz) · [Delivery decision](../../../supero-stack-upgrade/u5-delivery-decision.md)

The ten observed runner containers used the measured ad1c2057 runtime sha256:032b19778154c228b6e5fa837d87dd62d4942f6ecf6db5185fe210b6a7845f2d on isolated projects. The observer checked the manifest, live runner image, outcome counters and owned cleanup. The recording HTTP endpoints use synthetic tokens. No device or live push result is implied.

| Expanded test | Intents | Reserved sends | Requests | Acceptances |
| --- | ---: | ---: | ---: | ---: |
| History | 11 | 24 | 24 | 11 |
| Comment | 11 | 24 | 24 | 13 |
| Mention | 11 | 25 | 25 | 13 |
| Total | 33 | 73 | 73 | 37 |

The separate basic matrix produced 12 intents, four per producer, 25 requests and 13 accepts. In both matrices, intent 12 was accepted before worker death and again on recovery. In the expanded run, 20 intents ended accepted, five failed and eight remained unknown. Each intent used at most three slots. All four exhausted lost-positive cases had three acceptances. The four exhausted lost-negative cases and four exhausted rejections had zero. The ledger alone cannot distinguish the two lost-reply outcomes. The three pre-effect receive gaps each recovered with exactly one acceptance.

The expanded run recorded one acknowledgement for each of 66 duplicate messages and 33 terminal redeliveries. The two ledger and receiver samples 294.165499 ms apart matched on every intent. The retry and crash exercise used the original 60 and 300 second lower bounds. No request bypassed slot accounting. The backlog drained in 82.186 seconds with zero final pending counts. The two crash-after-acceptance cases each recorded two accepts. Both pre-effect stalls recovered with one. Dev used restart policy no, prod used always, in the synthetic overlays only.

## Two six-service Compose fixtures

Both isolated configurations ran the API with a reload child and the worker with Celery and its scanner on the measured image. The dev fixture sampled five HTTP 200 responses during PostgreSQL, Redis and worker restarts combined. The prod fixture sampled six. Each subsequent read committed exactly one view. These samples cannot establish continuous availability. The coordinated drain in each configuration returned two HTTP 206 responses and exactly two updates. Admission timeout returned 503 after 50.05 and 50.06 seconds respectively with no write. Each fixture ended with two idle connections, zero idle transactions and verified resource cleanup. The prod fixture uses the production configuration shape with synthetic inputs only.
