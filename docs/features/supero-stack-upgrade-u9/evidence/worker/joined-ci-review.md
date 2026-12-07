# Interim independent review of the joined fixture and CI

Reviewer `/root/u9_worker_review` inspected `3c4f2da6d834c44a79541baa762909be8a341203` against the U9 specification, the private-VM plan revision (SHA-256 `373610de18453e2e9e15df7ff9a964e99a5e6c873747dd00738fbc4daf5caf87`), and the U5/U6/U7/U8 fixture contracts. Verdict: changes requested for the linked client oracle, partial resource handling and readiness checks. The current matrix holds the joined-client row blocked.

| Severity | Finding and evidence | Resolution criterion |
| --- | --- | --- |
| High | The client commits a media row, separately runs the generic example task, and searches Kibana for the media GET. Its task and event set have no notification intent or receiver acceptance linked to the API mutation. | Keep integrated notification qualification pending until a real producer request in the joined fixture correlates to its stored intent, worker, observed receiver POST/accept and user-facing result. The isolated U5 receipts cover the worker separately. |
| Medium | Inherited U7 bootstrap marks db_started only after PG Cluster.start returns. A partial network, volume or container allocation during Cluster.start survives that flag. Joined.release can return success and write a cleanup claim without checking those names. | Track partial allocations, check exact labels, IDs and local scope before deletion. Verify postconditions for the complete known resource set, or preserve unresolved objects and report incomplete cleanup. |
| Medium | The gate accepts an absent author_session with a nonempty reviewer label. Expected and executed counts are both supplied by the row. The successful synthetic test uses the same undifferentiated evidence for every case. | Require a nonempty author and distinct reviewer. Bind required per-case inventories/counts to observed case IDs or independently recorded reference inventory. Describe human session provenance beyond what the JSON strings prove. |
| Medium | Joined.stage calls bootstrap without the original U7 check/acquisition of the pinned pgAdmin and Redis images. A fresh ELK VM can reach a pull-never bootstrap or start with those images absent. The 120/240-second measurements also start after build/create. | Verify/acquire the pinned images before service allocation; report the measured wait and the separate image/build/create times. Compare the actual measured interval with the declared criterion. |
| Low | The probe reports next(iter(received)) although the observer's successful event is stored independently. Multiple receipts can associate the wrong ID with a successful result. | Emit the completed event's UUID, plus its explicit correlation to the test request. |

Seven committed CI gate tests passed with python3 -B scripts/tests/test_u9_gate.py in a fresh scratch projection of these exact inputs. The review did not execute the nine-service startup for the author's fixture and does not qualify its runtime.

| Reviewed file | SHA-256 |
| --- | --- |
| scripts/u9_stack.py | e1e56c00ae33e1ca65ce7a630b1200bd8486496f9fb81e4301cfa58a51003a1d |
| scripts/u9_client.py | 12d3887a3f85100cc97020971901a73091673d418dac15d5f54f305a21b776e2 |
| scripts/u9_gate.py | 5853be0a193c095050b4d8d94e8d1dcaa4799985b3f47cbcc478b9f00cc21ce7 |
| scripts/tests/test_u9_gate.py | c0b432f6607c98ea531ef6a7575dbdd7c8740e6404171144e416d1f5749b9d3d |
| .github/workflows/supero-u9.yml | 9592be0a9bdbe98e5f6038001e55bd73bebacea62760f393a9626ce735dd4204 |
