# Independent local statistics product review

Reviewer session `/root/statistics_product_review` approved the scoped Flutter changes at `0018361cd27419ca26f4964c50d49e8a1a1a7b9d`. The exact product differs from published control `1f592cf4e1dcf229478a4a78f1f4d6f64a8be9be` in the three libraries below. The score is **100/100 for the local statistics batch**. The aggregate U9 gate remains blocked.

## Findings and verification

1. **Release blockers.** Both preconnection guards and the 11 verifier tests passed. Independent aggregate qualification exited 1 with G1/all-latest and G3/analyzer failing and 13 groups blocked. Remaining qualifications include signed physical-device flows, confirmed test providers, representative recovery and load, advisories, old-client backout and auxiliary usage.
2. **Scoped behavior.** No open functional findings on this candidate. I ran 38 cases through the public FriendHistory page, its edit/gear navigation, the statistics form, real history/user providers, real Flutter routes and a delayed synthetic HTTP receiver. They checked exact request counts and wire lists, acknowledgements, reconciliation, retained fields, errors, toast and navigation. Both orders of parent/child PATCHes resolved through the scoped read. After an uncertain read an ordinary new write completed. New drafts, hidden or disposed editors, displaced cache rows, duplicate exercise signatures and removed slots preserved their expected outcomes. Parent order retained fresh values across replacement; gear opened the live row. The separately tested friend's history displayed a read-only page with zero requests. The author's 32 actual-editor scenarios and eight historical deletion callback controls all passed. The latter reproduce the previously recorded deletion defects; the 38-case replay additionally measured actual optimistic deletion and deletion after a reconciled edit.
3. **Analyzer and regression.** I independently created a 622-path projection from the exact product, ran enforced offline setup and restored and checked the tracked analyzer options before and after analysis. Default analysis exited 1 with 243 infos and zero warnings/errors. All 243 survivors map to the control by path, line, column, severity, code and full diagnostic. The unique removal is static_exercise.dart:800:32. All 61 original identities, 15 mobile supplements, 13 focused cases, four prior screen cases, 24 interview cases and the external-provider runtime/analyzer probe passed. The compatibility experiments reproduced the existing named-parameter compile failure, import forwarding/file-name diagnostic and direct lock reclassification under their own modified projections.
4. **Rollback.** I applied the full reverse patches of all product commits in reverse order in a fresh scratch Git index. The resulting Flutter tree `fee56863c87155ff98e582f7479aeec4e85bbaba` equals the original. Its separate projection reproduced the original 244 diagnostic tuples, the 61 passing ordinary cases and six actual parent-entry controls. The covered/disposed faults and historical last-delete transition RangeError were observed on those restored bytes.

| Reviewed input or output | SHA-256 |
| --- | --- |
| friendHistory.dart | 5cc9e36a16284d0ff3fee3bed764ed96a5e1b490640198dd27674fc6218d975b |
| static_exercise.dart | 3dbc931cd3856c3554995ce540b7ca9d7423b3f35c13363f46d0bdc21a26ca8f |
| historydata.dart | 3f6ddbf4a8ad9a6f2692e45d9dd5e0d4c4448ec334fa590d821f76d328878df3 |
| Actual parent fixture | a1d3b4d901de800dcdbc61f3bd69b027c01b79e9ae9524d3e01396c913df6a4e |
| Actual parent replay | 52cdbed288309b1b1ec640531f2ea3119a6e811f286f0c4a3a9b8f0b30466e98 |
| Author's 32-case editor fixture replay | 905895ea91fabb534b13ace05c8239663e2245c54c50f76e2095cf50c7c7cf74 |
| Reverse patch and restored tree receipt | 901140b82128a8a2c102023bc401fa32cc4da7b3356aaf7eb99cba4957a32eec |
| Restored parent control output | 92484cbca9bf75b8cae06842d5039324a3ad8653173223b37d3bd9be03ec5263 |
| Full independent local receipt | 40faff4a229d5d7afa93925f76e169a86a05dfb290e528eab185ca094d627fe4 |

**Score and limits.** Behavior and wire contracts 30/30, lifecycle and cache ownership 30/30, analyzer/regressions 25/25, rollback and evidence 15/15. I independently executed the local product and controls with synthetic HTTP, cache, account and navigation inputs. The local products did not exercise signed devices, real providers, representative production conditions or hosted native releases. The independent native and final-publication reviews have separate evidence. Earlier findings are documented against their superseded product revisions.
