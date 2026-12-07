# Independent qualification gate review

**Verdict for the reported P1: corrected at `6d282ab3382c29865685535706afd11a23119ddb`. Whole-matrix approval remains pending.** Reviewer `/root/u9_plan_review` examined the checker, its 11 tests, the independent review on the earlier revision, and the correction in the approved plan. This review covers the checker and the expected evidence contract. [Original P1 and follow-up](https://github.com/TaikoYamaguchi/sdb_trainer/issues/14#issuecomment-7477251810)

## Findings

1. **P2, exhaustive suite review requires a complete observed inventory.** Independent single-member equality checks detect incorrect or absent expected observations. Point checks alone leave an additional unlisted receipt member unchecked. In the independent fixture, adding an unsolicited failed node alongside the 51 required passing node IDs left the G2 row green until the oracle also asserted equality of the entire raw members map. With that equality the added node correctly failed G2. Use the complete independently expected map for pytest when reviewing the full suite. For native list receipts bind the complete list, or verify the independently enumerated observation count and uniqueness with its exact member records. This condition applies to the eventual qualification-review bytes.
2. **Original P1 closed for required observations.** Each expected ID now has a nonempty list of JSON paths and typed expected values. Receipt SHA-256, candidate, reviewed matrix hash, independent inventory and summary counts are checked. A failed, skipped or missing observed required node invalidated a PASS row after the changed receipt was rehashed. A replacement ID, duplicate ID, an honest reduction of the counts after removing a required case, and inaccurate passing counts each invalidated the row. Independent reviewers remain responsible for supplying the expected IDs and semantic values from the contract, including acceptances and terminal states for the worker.

## Rerun

The checker SHA-256 is `4121b0ae1cf3756ad240ce64ab666d6ffc02db6e652d079f7724ff65c89dd552` and test SHA-256 is `bf98fa6dc0075f64cb9993df1f933d80320bf02b6a2dc7b49f684eb168128280`. Exact Git blobs were projected into a fresh local directory. `python3 -B -m unittest discover -v -s scripts/tests -p test_u9_gate.py` passed 11/11. Additional probe `python3 -B probe.py` used the measured 51-member pytest receipt, stored only private copies of its variations, bound the reviewed SHA to each fixture, and left other cases blocked. Two positive cases passed and all eight expected-negative cases were rejected. One boundary probe reproduced the unlisted-member behavior described above. The expected PASS per node came from the separate suite review and original verbose log. Fixture and aggregate results do not clear foreign devices, external providers, performance, advisory or operational requirements. [Measured per-node outcomes](server/pytest-members.json)

| Artifact | SHA-256 |
| --- | --- |
| Original verbose pytest output | `80ab1b6a98c5e1790e4ec77f84c603615c527bcd66630252e547b71dad881824` |
| Per-node execution outcomes | `3d8f2f88b7ba808ae315dcc6c3dfe35b4675d8f24a2ab5b33b8985914c9cde22` |
| Independent unit-test transcript | `e8e7ee1d858a823ab2a3b1653e0a588269e2ee3d2a20dae7e3f8d54b267d6191` |
| Independent diagnostic program | `24edaf9638e6faf173d89727cca5b9607a97b4c48632cd5685b98325d3d2580a` |
| Eleven diagnostic outcomes | `63b14796f9e946ae18cc3cf15b2e6488ac04ecf976ae6345f1e1d8fa29339a6b` |

This session changed no reviewed checker, product or tests. Full readiness requires a separately checked exact matrix, qualified receipts and independently founded per-member outcomes for each case.
