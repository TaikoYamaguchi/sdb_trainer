# Isolated G2, G4 and G6 observations

**Qualification remains blocked.** At `e84c61d39f7e69b85f0c7b32e972fe80163bb952`, 75 of the [97 previously unbound checks](../matrix-dec16/result.md) concerned these measurements. The [crosswalk](crosswalk.json) records 57 equal values, 15 differences and three missing records. Each entry identifies the original group, member, zero-based predicate index and key path in the [immutable review](../../qualification-review.json). These are comparisons, with no new passing rows. The other 22 unbound checks remain outside this collection.

## Fresh observations

| Historical members | Observed result | Equal checks |
| --- | --- | ---: |
| G2/api-wire-contract · pg19/comments-collection | HTTP 200, IDs 1, 2, 3, 4, 5, 6 | 3 |
| pg19/comments-ordered-thread · history 10 | HTTP 200, IDs 1, 4, 5, 2, 3 | 3 |
| pg19/comments-other-history · history 11 | HTTP 200, ID 6 | 3 |
| pg19/comments-empty-history · history 12 | HTTP 200, empty list | 3 |
| G4/feed-uncertainty · append_lost_reply_test.dart | One received upload, matching PNG bytes, dropped reply, ordered requests, pending.png and retained selection | 6 |
| G6/proxy-db-restart · dev | Six healthy services, zero host ports, one internal network | 3 |
| G6/proxy-db-restart · prod | Six healthy services, zero host ports, one internal network | 3 |

[PG19 receipt](comments.json) records one unchanged pytest case passed with no skip. A second disposable runner called the same fixture lifecycle and original seed test before four additional TestClient reads. All 12 returned row occurrences matched the original id, history_id, reply_id, writer_email, writer_nickname and content. No error, errors or detail keys appeared. The raw response digests cover the complete responses. The comparison covers only the reviewed fields. The collection query has no explicit ordering guarantee. This records the observed order. The positive probe verified both creates and the drop, restored overrides and observed zero credential reads or provider operations.

[Flutter receipt](mobile.json) binds the 628 projected inputs, locked Flutter 3.50.3 and Dart 3.14.3 environment, run arguments and raw stream hashes. The [unchanged control](control.jsonl) and [observed copy](observer.jsonl) each passed the same single test without skips. Two submissions produced PATCH, one loopback multipart POST and GET, in that order. The receiver found the generated PNG bytes in the body and destroyed the detached socket before writing headers. After refresh the selection still referred to the same pending.png. The original page and uncertainty-message assertions ran in both cases. Only the upload reached the local receiver. The other calls used the fixture client. This measures neither a real server commit nor delivery to a device.

[Dev](dev.json) and [prod](prod.json) reached the inspected state in 40.161 and 41.306 seconds from the observer's start timer, including bootstrap. Each namespace contained exactly the six observed container IDs on its own internal network. All were healthy, unprivileged and had no host bindings. All three fresh server projects verified owned cleanup. The original [worker archive](../uvicorn-dec16/workers.tar.gz) contains exact-dev and exact-prod restart journeys with different project IDs. Each original process receipt only enumerates backend and worker. The new inspections supply the three missing values per mode in separate starts. No pooling of timings or claims of simultaneous restart and fresh inspection.

## Two distinct nine-service runs

The earlier [matrix narrative](../matrix-dec16/result.md) paired the rebuilt database time with the pinned full-stack time. Preserve its bytes. Use these internally matched pairs from the [joined archive](../uvicorn-dec16/joined.tar.gz) and [raw member hashes](../uvicorn-dec16/joined-members.json).

| Receipt | Project | PostgreSQL / 120 s | Full / 240 s |
| --- | --- | ---: | ---: |
| joined-exact-receipt.json · rebuilt | supero_u7_07482dcbc093 | 3.741 s | 47.297 s |
| joined-run-receipt.json · pinned | supero_u7_13c265f4f687 | 3.728 s | 45.002 s |

Both runs returned zero for both stages. They identify source `54dc721fd911bc3b068bcbe5d5f832781fb34ba6`. Both staged context digests match the [fresh 92-file context](context.json), `db33c9c0d6da3d75acbe44bd715dc8b7ed725065ace6aa79a189ab2e6be7cd4a`. This includes the comment query and original test. The current revision is a separate source claim. The local image index 5dd51d76, pinned ARM64 manifest 8149a7ea and config 0663edfd are distinct. The fresh runner matched the index and nine layers from joined-image.json. Keep the [earlier 404 failure](../nginx-dec16/result.md) and [rebuild limits](../uvicorn-dec16/regression.md).

| Pinned evidence | Equal | Different | Missing |
| --- | ---: | ---: | ---: |
| candidate-inputs | 2 | 1 | 0 |
| nine-service-health | 9 | 0 | 0 |
| closed-network-and-mounts | 19 | 12 | 0 |
| receiver-posts | 0 | 2 | 1 |
| owned-teardown | 3 | 0 | 2 |

- The pinned receipt's joined.observed lists all nine healthy, unprivileged services, no published ports and the same internal network. The network member set equals the nine IDs. Network IDs in the crosswalk are joined by name to the single network inspection. The two volume records match by destination and shared source with Nginx writing and Logstash reading /var/log/nginx. Volume-only serialization cannot establish historical mount indices or independently enumerate bind paths. The driver checked full mounts against its generated model. The 12 differences are the member set, nine network mappings and two volume names.
- joined.journal records the worker ID and three accepted rows matching the history, comment and mention destinations in order. The generated tokens and worker differ from the older run. The checked journal read in joined-run.py implies success, but no exit was serialized separately. Keep it missing. notifications_exit measures the producer probe. A future material joined run should retain the checked read's own return code alongside its rows and worker ID.
- before.json and after.json show no containers or volumes and only bridge, host and none networks. pinned.log records a successful stop. No post-deletion socket or profile-list receipt exists. Do not infer deletion or touch old resources. Require owner-scoped post-deletion observations during a future authorized private run. Repeating an already valid journey cannot recover a historical exit or deletion.

[Commands and inverse](commands.md) · [Independent review record](reviews.md) · [Current release prerequisites](../matrix-dec16/result.md#two-failures-and-thirteen-blocked-groups)

The [unchanged gate](../matrix-dec16/gate.txt) still reports candidate drift, pending independent qualification, strict G1 failure, G3 analyzer failure and 13 blocked groups. Keep Firebase Admin 7.8.0 with HTTPX 0.28.1 for engineering. HTTPX 0.29.0 remains incompatible. The 194 infos, U3 refusal, earlier unknown simulator disposal, signing, physical and provider journeys, representative recovery and performance, advisories, backout and auxiliary evidence remain open. No release or PR while failing.
