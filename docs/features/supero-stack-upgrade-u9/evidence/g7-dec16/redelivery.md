# Observing terminal redelivery twice

Session /root/g7_workers reviewed b7eefb58066ac6e1b5a43ae6c34094d0aea89a6a against runtime 467fa18ce45b7154d13f50827826038b4e1f396e. Worker and overlay evidence PASS 99/100 (30/25/20/14/10). No scoped blocker. Device delivery, joined services, load, publication and release remain outside the verdict.

- High, inherited. A recording receiver cannot establish device delivery.
- Low, testability −1. The original summary used the same final record for both counters. The fixture checked pre/post values during execution and captured raw acknowledgements. The summary alone did not preserve two samples.

All 204 members matched the Git index and scratch bytes. The reviewer verified ten live container identities with 88 staged hashes per case, six successful guard/baseline outcomes per case and ten teardown receipts. All 33 expanded intents, 11 per kind, respected the three-slot limit. The 66 initial and 33 terminal duplicates each had one acknowledgement. Ordinary and pre-effect recovery produced one acceptance, ambiguous acceptance followed by success two, three lost accepted replies three, and repeated nonacceptance zero. Both U7 overlays recorded fresh acknowledgements and refused timed-out admission without increasing views. The unconverted Redis start exited 1. The conversion and restored predecessor preserved the job ID and successful acknowledgement. Read-only Git, shell, Python, JSON, archive and hash checks without live runtime, DB, network, device, provider, CI or publication execution.

| Reviewed artifact | SHA-256 |
|---|---|
| workers.md | b60ce59e57ed455f328b7911143c6ee31d65d4f806fe382fee22651bac703309 |
| workers.tar.gz | ab6c51594abcd3cc942c36a8c304e667566c12cbba8adac79b14018641837480 |
| workers-members.json | f3bfcb4d7860e861e5a215949e2cd493c06de80d28041960be14f79ef33aaed7 |
| worker-identities.json | aa230b5a4ddff50815e101c6024d9c7bde396faa4b5204e1d957379a00c125d6 |
| g6-observations.json | b340aed9170f5666c151bd006c3d71ac74b7277bc00efcce196ad1cb776b01df |

## Supplemental fixture

The [repeat run](redelivery.tar.gz) and [member hashes](redelivery-members.json) preserve two actual observations. Run `python3 -B witness.py PROJECTION 467fa18ce45b7154d13f50827826038b4e1f396e` from the same prepared scratch environment. Exit 0. This separate fixture used the scanned image and a fresh owned project. It added two measurements to a scratch copy of the expanded test, preserving the original assertions and tracked tests.

The first snapshot preceded the 33 terminal submissions. The second followed their acknowledgements and broker drain, about 267 ms later. Each sample independently recorded 73 POSTs, 37 accepts and 73 slots. Counts and state matched per intent, all 33 terminal messages were acknowledged once and the final three counters were zero. The live image and cleanup are in witness/live.json and witness/expanded-teardown.out. The older summary remains as originally recorded.
