# Independent checks before publication

These are author-recorded summaries of separate read-only sessions. Scores cover each limited assignment only. None approved current qualification or completion of PlaySpec implementation.

## Controls and scope at 941d3258d77cf9af2ddd186b59a708f33926c7d4

- `/root/matrix_control` passed the historical control review, 100/100 without deductions. High severity for qualification, the two fingerprints differ and the old plan, result and recovery hashes no longer describe the current tree. Medium severity for interpretation, the four U4 identities occur outside the ordinary 74. The reviewer verified 313 IDs and 1,904 predicates across the historical 19 passing groups, their 27 evidence paths, both mobile streams, in-memory rejection of stale, skipped, missing and substituted evidence and the real failure. No current approval, runtime, CI or field execution.
- `/root/matrix_plan` approved the exact [Step 7 scope](scope.md) SHA-256 `e52c59846728c42fbb310fe55ae57a0ef6b893a495a8f2859ec8bd259d2a6b6c`, 100/100 without findings or deductions. The reviewer distinguished the review publication from the reviewed revision, required separate fixture hashes and checked trigger scope. Static review only. Existing U9 plan items 2 and 7 and recovery item 6 cover this work. No new plan or gate decision.
- Both sessions retained the two failures, thirteen blocked groups, U3 refusal and unknown historical disposal. [Source and receipt hashes](comparison.json) include the original and current document bindings. The gate SHA-256 remains `4121b0ae1cf3756ad240ce64ab666d6ffc02db6e652d079f7724ff65c89dd552`.

## Candidate d21688e2cc33dc22070a6e36bb9e0ee04ecb0ffe

`/root/matrix_candidate` passed the 14-file offline candidate, 100/100 without findings or deductions. The matrix-dec16 subtree is `9b08256f9a47cd411faa4411e6dff9709cb0b358`. The reviewer independently reproduced G0, checker and freeze tests, gate exit 1, both fingerprints, all historical members and predicate totals. The reviewer parsed 14 Flutter streams, matched 14 archived job logs and reproduced the child, refusal, native and comparison records byte for byte. No live runtime, device, network, CI or field execution. Handoff, final inverse and publication remained outside this review.

| Artifact | SHA-256 |
| --- | --- |
| compare.py | `00b1c89511142a350ca40ec4f308b339335127a6e1daa39387cbfa6c8e9c3dae` |
| comparison.json | `79944d1c850c013b6080a25a883e716e8a8d8c626b3c0f62c7da126116667c17` |
| refusals.json | `1fe97ceed1bbec2c9df30e550ee65db37ebee2c41c45e5fc85efd2148324ecf0` |
| native.json | `0a74eae63812b158a34f611c696329795c225e241229d4739f1f89da85d18518` |

Final evidence, corrections and remote verification are tracked on [issue 14](https://github.com/TaikoYamaguchi/sdb_trainer/issues/14) against the reviewed commits to avoid a self-referential digest.
