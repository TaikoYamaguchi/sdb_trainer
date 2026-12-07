# Independent U9 worker and broker regression

**Verdict. The isolated G6 worker/Redis cases passed on the merged U8 product.** Reviewer session `/root/u9_worker_review` evaluated product commit `4d8c1d06775e44975a36cb0940be507ddfe38e85`. The backend tree was `99b8e3393a00c5092590cb2ae281a7ca4f7c2a85`. The U5 evidence tree was `f5d51b4f2b4b44dd9f7e28ec9c80d5fbca6ee6e0`. The U5 decision SHA-256 was `03b864ff00d956ec5b47da9be85ec9cb988728e2d836af76575215104d6a71ae`. U9 spec and plan SHA-256 were `d79f55effde0ceb83cce72f0604232567b241ec2d6e6fe07937a6108efe8720f` and `3d26cf234d96bed530d42711b51c9c6fe4f2684377dc7f8934302ee252f09dc6`. The reviewer verified staged source hashes against that product commit even when other documentation commits were present in the run manifests. The product and its existing tests were read-only.

## Findings and scope

1. **Release qualification remains blocked for device effects.** The observer is a non-idempotent HTTP receiver on the private runner. Mobile display, taps, sandbox FCM/APNs delivery and previous/current clients through Nginx require their own observations.
2. **The U5 reproduction command provisions PostgreSQL 12.** U9 qualified the retained PG12 path and then repeated the product matrix, boundaries, edges, envelopes, drain, overlays and backlog on PG19.0 with the current Redis 8.12.1 command and image digest. The PG19 database used its reviewed volume root under a unique project/DB name. The PG19 cases exercised the application against fresh PG19 databases. Separate U6 and joined-stack tests cover restore admission and the nine-service topology.
3. No unresolved worker defect was observed in the measured scope. One setup mix-up supplied a PG12 preparation token to the PG19 driver. The driver refused the incompatible image in preflight on both run and cleanup. The reviewer recovered each token from its exact manifest and used independent output filenames.

## Observations

| Fixture | Result |
| --- | --- |
| Connection isolation | U6 negative ran 58 baseline and six U6 refusals. U8 ran 12. The transport guard rejected six test-target inputs with zero transport calls. All fixtures used the verified local Colima socket, no published ports and synthetic provider inputs. |
| Runtime and API | On each PG12/PG19 worker test project, all 51 collected backend tests passed, with 20 warnings. All seven collected safety tests passed. No suite items were skipped. pip check exited 0. The positive DDL/middleware probe recorded zero credential reads or provider calls. On PG12 the normal example returned HTTP 200 and its expected worker result on Redis 8.12.1. |
| U5 receiver matrix | Twelve intents produced 25 POSTs and 13 accepts in the original fixture. Its prefork worker was killed after the observer accepted the crash request. The scanner and replacement worker recovered the intent. Twenty-four duplicate messages were published during processing. Twelve terminal duplicate messages were acknowledged, leaving all slots and effects unchanged. The shortest observed first retry was 60.7122 s and the shortest second retry 300.3937 s. The provider's longer delay was honored. |
| Expanded per-producer coverage | Each of history, comment and mention met all seven receiver/durable-state rows below. Together with the original controls, 33 intents produced 73 send POSTs and 37 accepts. All 33 terminal duplicate ACKs preserved their counts, and all three queue indices reached zero. |
| Loss before external effect | Each real history, comment and mention producer lost an already-popped envelope before a send, then received a replacement publication and duplicate ACK. Each ended accepted, with exactly one reserved slot, one POST, one accept and empty broker indices. Duplicate ownership, a reassignment and an expired intent yielded zero immediate sends. Verified re-registration of the original owner allowed its single send. |
| Transaction and worker faults | Forced producer rollback preserved its before/after counts. Loss of worker ACK after durable success produced one acceptance. A child hard time limit after the first external accept allowed two accepts. Loss of eligibility after a rejected attempt suppressed further sends. Later permanent rejection after prior ambiguous acceptance retained unknown. Expired and wrong-version envelopes each had a direct ACK, while the older example task completed successfully. |
| Dev/prod supervisor | Both overlays recovered an ambiguous death with two observed accepts and a pre-effect stall with one accept. All four runs ended accepted with empty ready/unacked indices. Synthetic busy work ran five jobs across 82.014 seconds on one boot without a false restart. |
| Drain and backout | One ready, one unacked and one unacked index entry were present alongside a future retry at the write fence. All three intents completed with one accept each. Ready/unacked/index counts were zero before the old worker joined, and the three final journal histories retained SHA-256 `0098329783f8d3ed791b9fba7ccc957fad91c3ea86496716b09f4bd38f747a65`. The old control task ran. A separate fresh-volume Redis 7 RDB→8.12.1 AOF→7 restore preserved the old envelope and ID. The archived U5 corrupted-storage comparisons were outside this focused positive backout. |
| SDK credential and transport | An offline ephemeral signer used two token requests after a synthetic token-service error. Exactly one FCM send POST was observed, returning a retryable 401. Zero credential files were opened. |

The durable decision table below applies separately to history, comment and mention. The receipt contains actual POST counts, observed accepts, slots and terminal state before and after the terminal duplicate ACK. A possible earlier acceptance remains visible in the journal even when the observer knows whether the earlier POST took effect.

| Injected send outcome | POSTs | Accepts | Durable terminal state |
| --- | ---: | ---: | --- |
| Ordinary success | 1 | 1 | accepted |
| Definitive rejection, then success | 2 | 1 | accepted |
| Accepted, reply lost, then success | 2 | 2 | accepted |
| No acceptance, reply lost, then success | 2 | 1 | accepted |
| Three accepted sends with lost replies | 3 | 3 | unknown |
| Three lost replies with zero accepts | 3 | 0 | unknown |
| Three definitive rejections | 3 | 0 | failed |

[Original receiver observations](receiver-matrix.json) · [Per-kind observations](receiver-expanded.json) · [Recovery observations](recovery.json) · [Per-project commands, hashes and cleanup](runs.json) · [Reproduction commands](replay.md) · [Exact fixture transformations](fixture-inputs.json)

The worker package has no npm test entry. U9 still requires the integrated startup, physical-device, provider, representative staging performance and operational recovery qualifications.
