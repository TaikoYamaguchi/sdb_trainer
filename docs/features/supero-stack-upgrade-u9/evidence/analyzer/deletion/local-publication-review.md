# Independent local evidence publication review

Reviewer session `/root/deletion_review` audited and replayed the local evidence at `43b42ad7c350707fcbf7a2ab8f776333636d4865`. Its Flutter tree `27e27f90375bc82d75d236e10229c4874404d4e5` is identical to product `bdbee6c232a22836bdd6a62c51aa8fb4403e317f`. The control is `ede338f73c70742a39f32d74b7e11fe448f58719`. Plan `1183e5e98a3aa2599ad009eb7df86ef4e3e79788` has SHA-256 `6c84481a8cde2964c7408a46b2f08098f618ca7138ae9f83202eb63e4add562b`. The reviewer left the issue worktree read-only.

1. **Release blocker.** The two preconnection guards and all eleven checker cases passed in my replay. The aggregate exited 1 with two failed and thirteen blocked groups, as documented. G1/all-latest and the default Flutter analyzer remain failed. Live provider, physical device, signing and operational requirements remain pending.
2. **Local evidence fidelity.** No blocking finding. I checked all nine control/product projection manifests against their recorded revisions, tracked configuration bytes, original 61 machine-test identities and raw analyzer outputs. The eight comparisons account for every occurrence. Only the first product introduced a brace diagnostic; the final product has 241 mapped survivors and just the two specified removals. The published intermediate widget failures remain recorded. Across the second, fifth, sixth and eighth revisions I verified the additional suites and compatibility log hashes. In particular, the fifth and sixth receipts and synthetic manifests separately bind `5d6f235b` and `6b3bf632` in their unique verified directories. The final 179-case suite and three focused checks match their machine events. All 20 additional reviewer cases and the separate nine-case pagination receipt match their logs. I checked all 34 tar members against both the inventory and the original reviewer fixture/report files. The overall result, deletion result and plan contain 56 resolvable relative links. The earlier statistics publication review matches its original independent SHA-256.
3. **Reproduction note.** For the scratch-only pagination attachment, concatenate the projected lib/pages/feed/feed.dart with the archive's pagination/feed_observer.dart.inc into its sibling lib/pages/feed/review_feed.dart. I verified the composed file SHA-256 against the recorded receipt. The result document describes the same-library attachment; the exact filename is also imported by the archived fixture. No product file needs to change.
4. **Rollback.** I reversed the eight exact binary patches in their recorded order in a separate scratch-clone index, checked each patch digest and obtained baseline Flutter tree `1aad5bc2b7afc80817f3ea250d0015c43f4a66b5`. I matched the original 61-test and thirteen-observation rollback replay receipts and machine logs. Earlier independent control runs used that same tree.

| Artifact | SHA-256 |
| --- | --- |
| Overall U9 result | 8fa0f095c6aa389d5ca5f34beac51879ea283fb8a0da6e5b4606e804c2ea5e5a |
| Deletion result | 7c7a64ce53b71c181987d10d9d5dfd5deadde78a11cfa4a2f317ecc60e603e3d |
| Verification archive | 5b5cdc1298fdb3b52a5c12b434c77a01117552169a7000fb2ebac2c3e7c4406a |
| Diagnostic archive | c0b4b217b65db85218d6d2fbd3e277caff14d094bce0d2dd4d2165cf2dfde555 |
| Reviewer fixture archive | cf7f3e7f7427848e61ac6bb78577cf5df60c1790d7bd5798ab481450083573fd |
| Prior statistics publication review | d1c4fb4de1cf4d5912e9a4462706c7610b09c5a72058fad346fa844b5a71c209 |
| Independent per-revision audit receipt | 4467eba970095936d3ae70116bf6d1aecb744e7e873a38ce36c843a1ba8ba7a5 |

In a second, fresh product projection I ran the offline enforced resolution, tracked analyzer (241 infos, exit 1) and all 61 original identities. From the committed archive and tracked fixtures I then reran the 179 combined cases, three focused cases, nine pagination cases, plus 3 additional detached-deletion/first-load cases. Each run passed without skips. Fresh archive replay receipt SHA-256 `ef812b32a2e8dbabf1dff19f349f99558c7bfbad385f029302f80f6639fe6cb5`.

**Scoped verdict approved, 100/100.** Source and inventory, actual regression observations, independent receipts and rollback/qualification each scored 25/25. Zero deductions. Hosted native builds and final remote publication were outside this local audit. No physical platform, provider, production data or service was accessed.
