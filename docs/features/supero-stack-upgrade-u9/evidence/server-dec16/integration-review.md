# Independent joined and load evidence review

Session /root/server_joined reviewed 7a89bc18f82d49850eb8f7c6b0d24a5d9e59c74e for product d3ea20b942d97c08b9847e5cb79b41762aed6518. **Scoped PASS, 99/100.**

1. High release blockers remain for G1/latest, G3, G7, signed devices and providers, operational recovery and backout, representative staging and auxiliary evidence.
2. Low testability limitation, −1. The ordinary build records its shared context digest without live backend and worker image IDs. Only the second run establishes the audited image binding.
3. No scoped blocker. All 19 joined and 14 load members matched the manifests and scratch. Both original VM receipts matched verbatim. The reviewer checked the ARM64 archive, configuration, twelve layers and inventory for the API and worker. Nine healthy services used one internal network with no host ports. Each of three intents used one slot and matched one journal acceptance. Both runs produced matching detail, one Kibana result, 4/5/4 restores, 14 rollback and 15 normal records. Empty snapshots and VM shutdown verified.
4. The driver and tracked client hashes matched. Across 1,600 observations each arm retained the same 400 request identities and zero errors. Recomputed p95 values were 23.210, 23.896, 24.079 and 27.919 ms. Pair differences were +2.956% and −13.754%. Pooled p95 went from 25.079 to 24.079 ms (−3.987%). Error delta 0.0 percentage points. Maximum dispatch lag 33.891 ms.

| Input | SHA-256 |
|---|---|
| Projected build context | c407ec8a076341c4edcd28ef4401077220b0e1e4bc9bb87d45fc8ebea58fa7b0 |
| integration.md | 869525cfddba1d04a02cd13e6324928dc6b860f63a1f850e34d7476818f80932 |
| joined.tar.gz | 5421d6a0e345a59109f2bad0f9db6604ceddf51a0f1f109be0a391c67b87e118 |
| joined-members.json | 8a4b14c0a9ba770ae13c7dd984163839117006053f72a7868def050a9572e462 |
| load.tar.gz | c09ae95f84418f707c08a9183577dc8b5ff4873476719abe43a38b96bd035ca0 |
| load-members.json | f46edf763341abc77f5e1b228e5f1fafcf4c91d46ca86dcfaa39ac7e3172a92e |
| worker-review.md | c420de5026d1d2db747d64e9267a423235accfca1f0d3119db85ed0784d77d9d |
| U9 result.md | f02a39a47eb2bfb8fbccbdb72f8a41090bd713f3e61242825d6ea764153d501c |

Correctness 30, contracts 25, failure handling 20, testability 14, scope 10. Read-only Git, SHA-256, Python, archive, JSON and driver inspection. No live engine, database, network, provider, CI, publication or staging execution.
