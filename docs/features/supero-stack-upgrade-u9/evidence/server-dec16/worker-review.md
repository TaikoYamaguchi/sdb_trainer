# Independent G6 and U7 review

Session /root/server_runtime verified ebd30f80dedb9466f9c22612e41ab57d42403614 and re-reviewed the sentence corrected at 6cda546c700680a191ecd080def891ac06e71b19. Product d3ea20b942d97c08b9847e5cb79b41762aed6518. **Scoped PASS, 99/100**.

1. High release blockers. Strict resolution, G3, G7 advisory disposition, signed devices, providers, operational recovery, staging and auxiliary requirements remain open. Joined and load reviews are separate.
2. Low testability limitation, −1. Five worker projects retained live image IDs. Five have generated tag, context, inventory and log evidence. The report states this limit.
3. No scoped blocker. All 203 archive members matched scratch and the manifest. All ten projects matched 103 non-pip packages, passed 52 baseline cases and seven safety cases, and recorded owned cleanup. The 12- and 33-intent matrices produced 25/13 and 73/37 POSTs/acceptances. The reviewer checked slots, outcomes, duplicate ACKs and minimum expanded delays of 60.475 and 301.105 seconds. The longer delay reached 66.972 seconds. Each broker gap recovered one acceptance. Both policies recovered one acceptance for a pre-effect stall and two for death after acceptance. Both overlays verified healthy process trees, fresh probes, restarts, backlog and cleanup. The correction agrees with credential_transport.py lines 46–54 and 78–80. One retryable 401 send followed OAuth 503 then 200.

| Artifact | SHA-256 |
|---|---|
| Initial workers.md | 1985388ff21946b69cae2a52e745cc526343688cc53b0ae4eac46b5e0ef88203 |
| Corrected workers.md | 99ea3d50dad99c89c5a8bac6584e03169a0cc0d5eb839b5b83207c00df279961 |
| workers-members.json | 57048e6fabdc65201a8c20ae58f2f153b58b06be93ee80c394c2a387fd2e7200 |
| workers.tar.gz | 0beb6ede186b5a40eb68660483cf5b2f7956597624cdb9f824fcba0935177cb8 |
| evidence-review.md | b53f290ac26701e9b441b705ece9985fbe86b275a87519e530eff38f63eb0751 |
| g6-observations.json | ee8bf413f26050a3d4ef167c28f6bd2ca410e4ec6b011f0e3e267344b71ec44e |
| worker/expanded.out | 1254da699db962b4de0c9c1cec120323baa74d8df2656ca51c4d65abcc044013 |
| worker/overlay.out | 5e029b3a15dca61f193bc8bb22bf84f3f1dc5adf147cf2d75dc94400730b2f60 |

Correctness 30, contracts 25, failure handling 20, testability 14, scope 10. Read-only Git, SHA-256, archive, Python and JSON inspection. No independent Docker, database, live provider, CI, deployment or publication execution.
