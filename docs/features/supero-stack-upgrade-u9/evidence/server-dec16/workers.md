# Worker and service regressions

The [203-member archive](workers.tar.gz) and [SHA-256 index](workers-members.json) cover product d3ea20b942d97c08b9847e5cb79b41762aed6518. Both service overlays used the frozen ARM64 image 7189d972669db0f7adccefbffaf7c0aa9eb79fc7ef02da78bc1a68f2db81b347. The server Redis version stayed at 8.12.2. Only the Python client changed from 8.2.0 to 8.2.1.

## U7 service behavior

Ran python3 -B overlay.py dev and python3 -B overlay.py prod in synthetic Colima projects. The prod name selects the Compose configuration. No production resources or credentials were used. Each run rechecked both negative sets and the local socket, verified healthy API and worker process trees, and exercised the proxy, admission, media, PostgreSQL and Redis restarts, coordinated drain and backlog. The database and Redis recovered with fresh worker acknowledgments. Both projects removed owned resources.

| Fixture | Worker ready (s) | Five jobs drained (s) | PostgreSQL restart (s) | Redis restart (s) |
|---|---:|---:|---:|---:|
| dev | 21.21 | 81.94 | 6.276 | 7.068 |
| prod | 21.19 | 82.29 | 5.127 | 6.998 |

## Redis delivery

Ran python3 -B worker.py PROJECTION d3ea20b942d97c08b9847e5cb79b41762aed6518, python3 -B worker-extra.py, python3 -B worker_ids.py and python3 -B reconcile.py. The scripts staged the reviewed PG19 projector and expanded matrix from evidence/worker/fixture-inputs.json. The extra legacy arm used the earlier PG12 fixture. Each new project tag first identified the fixture build. bind.py verified the staged context against the candidate excluding the extra Alembic configuration in the frozen image, then bound that generated tag to the exact frozen image before startup. All ten tags, pip freezes, baseline results and owned teardown records were checked. Live image IDs were additionally sampled for expanded, edges, envelopes, overlay and backlog. The remaining five cases have tag and log evidence only.

| Receiver comparison | Intents | POSTs | Acceptances |
|---|---:|---:|---:|
| Original matrix | 12 | 25 | 13 |
| Expanded matrix including the original paths | 33 | 73 | 37 |

The matrices overlap. The receiver observed one acceptance on ordinary success, retry after conclusive rejection and recovery after a lost reply without prior acceptance. A prior acceptance followed by a lost reply or worker death could yield two acceptances. Three lost replies produced zero or three acceptances depending on prior effects. Three conclusive rejections produced zero. No intent exceeded three attempts. Every terminal duplicate was acknowledged without a new effect. Each history, comment and mention broker gap recovered one POST and one acceptance. The expanded run retained the real 60-second and 300-second retry floors and the longer provider delay.

Both restart policies recovered one acceptance for a pre-effect stall and two for death after acceptance. The dev policy required explicit replacement. The prod policy restarted once in each case. The queues were empty. The suite also exercised transaction rollback, invalid envelopes, contention, hard limits, drain, backlog, legacy handoff and Redis backout. The isolated credential fixture used synthetic claims. OAuth returned 503 and then 200. The single send returned 401 and was classified as retryable. No credential file was opened. These receivers do not establish provider or device delivery.
