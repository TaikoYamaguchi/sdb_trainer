# Independent statistics product review, first candidate

Reviewer session `/root/statistics_product_review` evaluated product `cd45a15d72267711bc1af004df825bcb3358eef6` against published control `1f592cf4e1dcf229478a4a78f1f4d6f64a8be9be` and the statistics disposition in issue #14, comment 7490678529. The reviewed source SHA-256 values are `9363d259b094a7730f6ce9ff3d16ade79f0f55e607008a6272272d79b7459f1e` (static_exercise.dart) and `a19f832ec5a1a784f90e6d7acfd2369db3b47a0ecc58844271829d9ba7658575` (historydata.dart).

1. **High.** The overlapping-write recovery misses the actual parent editor. I opened FriendHistory on its real history model, entered edit mode, selected the gear, changed weight 10 to 23, submitted, dismissed the detail, reordered the parent exercises, and pressed 완료. The two full-list PATCHes acknowledged the same account and history. The synthetic receiver released the parent reply first. The statistics reply then overwrote the newer first exercise with the pre-reorder order and weight 23. The receiver counted two PATCHes and zero scoped GETs. The candidate cannot establish authoritative order. Coordinate the parent's non-deleting full-list PATCH with the same record/session and test the normal parent's existing behavior.
2. **Medium.** The tracked analyzer removed the async-context diagnostic but introduced `curly_braces_in_flow_control_structures` at static_exercise.dart:833:93. Expected 243 infos and zero new locations. Observed 244 infos, zero warnings/errors, exit 1.

I independently projected the exact revisions with 622 allowlisted paths, offline enforced dependencies and tracked analyzer options compared before and after analysis. All 61 named ordinary tests passed on both products. The independent real gear-entry fixture's final control replay passed all six expected-control cases, including the existing covered and disposed defects. On last deletion the historical product also throws RangeError while building the removed history row; the candidate safely handles that missing row and preserves the single DELETE. On the candidate, 22 of 23 additional/foreground cases passed, including actual partial and final deletion, deletion after a successful edit, alias isolation, background and disposed replies, edit/undo, replacement, epoch, cache refresh, uncertain read, reversed acknowledgements and superseded scoped GET. One mixed-parent case failed.

| Receipt | SHA-256 |
| --- | --- |
| Control tracked analyzer and ordinary tests | f7f15c15552b27d835cfd993e23a1a6ec2103b075dd31a9f0b9950a0054a0939 |
| Candidate tracked analyzer and ordinary tests | 7a2cc44676a3cd87a098402ae08fc8aae7255235d122e0c6a32b26304a178e27 |
| Candidate real entry fixture | f09e6b3a2c9ab90795fb5b4dd1b5d14f84c8959c1af3e9c5bae885687c870c25 |
| Candidate machine test output | 1e6e61e3f3d82552f4af940b467dd83ab153a7cc716ccf3a33f0a5235b6652af |
| Historical real entry control output | a107ec9009cadcb4601b3ac0844674d264275c7aa6f1f88ebbb568d0d7689b6f |

**Verdict.** Needs revision, 78/100. Deduct 20 points for mixed-entry write-order loss and two for the introduced analyzer diagnostic. This review used a real Navigator, parent/widget, history and account providers with a synthetic HTTP receiver and storage channel. The initial product was reviewed locally. Hosted native, physical devices, providers, operational gates and final U9 readiness have their separate evidence.
