# Independent local evidence review

Session `/root/g3_evidence` reviewed `8d3632eeb30b55acfbd60bbc3299d57f345151e1` on `14179043e3977a947bb36890bd117e2eb77bf829`. Scoped evidence approved, no evidence blockers.

1. Release remains blocked by analyzer exit 1 with 194 infos, G1 and G3 failures and 13 blocked groups. Hosted evidence and remote publication have separate reviews.
2. Low, one point deducted for testability. The archived contract.py references earlier scratch fixtures. The weight_goal test covers construction, field access and toJson. It does not call fromJson. Clarify this distinction in the result.
3. All 12 changed blobs, 127 local and 390 expanded archive members matched the manifests and scratch bytes. The reviewer checked 626 input hashes on each of five expanded projections and reconstructed all 653 execution identities across 53 commands from raw events against the previous local and plugin archives. No skips or failed tests in those groups.
4. The reviewer checked all locations across 231, 199, 195 and 194 findings, with 32, four and one removals and no new occurrences. Verified all 61 identities per revision and tracked configuration equality. Checked all 194 ledger entries, 115 naming dispositions, 27 imports, five dynamic callbacks, constructor negatives, focused widget tests, failed initial assertions and unchanged gate output.

Correctness 30/30, contracts 25/25, failure handling 20/20, testability 14/15, scope 10/10. Score 99/100. Git, SHA-256, Python archive, source and event review. No independent Flutter execution, network, hosted, operations or provider qualification.

```text
e24aee81931148f2b70fde6a40f4ffad65ddf4e8138b75a621d5f8e9925dcbfd  evidence.sha256
30f8187e28d921d94b30d5af94f16bbcc11a59164c3997a153da239d55d8a5fd  state-api/result.md
21d20b096b3d15fdfa79c653bbd854d15076c6287b5fa314f59b5800eba9853c  U9 result.md
c377fcd943f52574485b832a800ccb3f3e025dab3c44e6f1d1bbffbcb0792dc4  expanded.tar.gz
e92f608524c95b0fc9d1605175375a699dc9fe529ff25dc367a7edb70c005f01  expanded-members.json
097b27df36511712ab2192f0a7382cf6fba37b8de46442d384250162530fefd3  local.tar.gz
a71066bab06ae6eb20381f053cd85e2cb72cf742ae40da33ab6b977fd8d16578  local-members.json
```

## Re-review of the corrections

The same independent reviewer checked `15423cc98ead6687ebf9439b19a4e40206da66b3`. Result SHA-256 `15753e9672248afdb61da9acdd3bc8a2790b3f3f7e70b116a769927a32a1c9bc` accurately limits the serialization claim. All eight fixtures matched the prior scratch copies. Low portability finding, 99/100 with one point deducted for testability. The compiler fixture archive `4f61eec8668f304aa0dca43147a1991e0450f6ece0627096ff3fc400e9468965` contained macOS metadata entries.

At `399961856f2ecd3ee1111a7f72c3361de54d16d9` the reviewer verified the removal of 22 metadata entries and one directory entry. All 13 control files and eight contract inputs retained their bytes and modes, including executable control/run. Final archive hashes below. Correctness 30/30, contracts 25/25, failure handling 20/20, testability 15/15 and scope 10/10. Scoped approval 100/100 with no deductions or evidence blockers. Git, SHA-256 and archive comparison only. No Flutter, network, hosted or field execution.

```text
3b5791b8ae3010dedfb37a304cf279552449c9bdfac81afd0e5fc8065a80735b  control.tar.gz
3861a2d7beb124774b6abf89c72777b4c8c608e8dea9f8fb35543355ca0c2886  contract-inputs.tar.gz
```
