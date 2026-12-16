# Recording receivers and process recovery

Product dadd1fd78577f9d4e2e015b1a7797dc67cf52181 used ARM64 image sha256:c181d021c8461e32d5ab521ee7424cd91286a3fcecf6c1bfccc6102a590b7f5c. The [archive](workers.tar.gz) and [member index](workers-members.json) preserve the per-project observations. The [drivers](drivers.tar.gz) include the collector. U6 and U8 negative checks ran first. The ten PG19 project runners had ten distinct live container IDs. For each project the observer compared the image and label, manifest, context hashes, six command outcomes and freeze. All six checks exited 0. Each owned teardown completed. The process probes used generated accounts and private networks.

## Attempts and acceptances

The [delivery contract](../../../supero-stack-upgrade/u5-delivery-decision.md) bounds requests to three per intent, including any transparent sends. Ambiguous replies can result in duplicate acceptance. Retry exhaustion can also leave a missed push. The basic matrix recorded 25 requests and 13 accepts for 12 intents, including a worker death after the receiver accepted intent 12. The expanded case below includes the corresponding scenarios. Its totals stand alone.

| Producer | Intents | Slots | HTTP requests | Receiver accepts |
| --- | ---: | ---: | ---: | ---: |
| History | 11 | 24 | 24 | 11 |
| Comment | 11 | 24 | 24 | 13 |
| Mention | 11 | 25 | 25 | 13 |
| Total | 33 | 73 | 73 | 37 |

The expanded fixture retains the original assertions and adds live ledger and receiver sampling around terminal redelivery. The two samples were 363.175782 ms apart. The recorded posts, accepts, slots and state matched per intent. Each of the 66 earlier duplicates and 33 terminal deliveries had exactly one acknowledgement. The 33 terminal trace sequences fall between the samples. Pending counts ended at zero. Slots were sequential, with at least 60 seconds to the first retry, 66 for the longer delay and 300 more to the second retry.

Twenty intents reached accepted, five failed and eight remained unknown. For example, comment 5 exhausted three slots with three accepts and lost replies. Mention 6 exhausted three slots with no accepts. Both remained unknown. In separate broker-loss cases before effect, each producer recorded one request and one acceptance. The no-network credential fixture exercised a synthetic 401 with two token requests, one send and zero credential files opened. No provider or device conclusion follows.

## Shutdown, backlog and restart

The history, comment and mention boundary cases, eligibility, transaction rollback, contention, envelope handling, legacy example, Redis backout and drained handoff are recorded in g6-observations.json and the raw outputs. The fence went from [1, 1, 1] to [0, 0, 0]. Three intent states survived legacy handoff. The backlog drained in 82.22 seconds. The four standalone worker overlays ended with zero pending work. The ambiguous death after acceptance recorded two accepts on both dev and prod. The pre-effect stall recorded one on each. Dev restart counts were zero after replacement. Prod used the always policy with one restart in each case.

The two six-service overlays observed the same healthy API and worker image, Uvicorn reload child, Celery and scanner processes on private networks without host bindings. HTTP and TLS returned 200, the 51,380,224-byte upload survived backend replacement and the oversized request returned 413. The timeout probe returned 504. After individual PostgreSQL, Redis and worker restarts, each fixture retrieved all 51,380,224 bytes and counted one committed view per case. Coordinated database restart preserved both range responses (206) with two committed views. Busy queues drained in 82.19 seconds on dev and 81.88 on prod. Both fixtures rejected all nine invalid readiness and store cases and removed their owned containers, networks and volumes.
