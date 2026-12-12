# Independent local mobile product verification

Reviewer `/root/prior_cases` reviewed evidence commit `8a909ba9934e48dadcd30c60767cb20b9e7ef6ca` for product `944b764ec7e7b0bb152de747197760f66639c302`, baseline `1bf369a032a9ba052ba55833cf8b6c8351f4f7bc`, and plan `d5af8978e384fb3d8e9d4e447e3df120033a1ab4`.

## Findings by severity

- **High, inherited release qualification.** The independently reviewed graph still carries two published High nanopb advisories pending app-specific applicability. Both graphs still report 231 analyzer infos and analyzer exit 1. Existing aggregate, hosted, real-provider and field release criteria require their own evidence.
- **Medium, corrected local coverage omission.** The reviewed commit's regression bundle contained the four-category workout tests and public model negative control. It omitted a candidate execution of three separately archived workout and overlap groups covered by the approved plan. The independent supplemental replay accompanying this report executed the full 201 identities and checked the route receiver data. The original commit remains an accurate record of the subset it contains. The additional evidence must accompany the local product qualification.
- **Low.** No local product discrepancy in the compared identities, expected outcomes or tracked inputs.

## Independent checks

`python3 -B audit.py` parsed raw Flutter machine records, mapped every test ID to its suite and completion, verified skip and failure flags and compared historical identities. It reconstructed the diagnostic records from both raw analyzer streams and rehashed the suites, controls, user-supplied runner inputs and published artifacts. All 14 embedded source snapshots matched their scratch originals. The old mobile tree at service product `94bde503` matched the source baseline. After enforced offline dependency resolution, both projections restored the canonical analyzer options before analysis. The pre-analysis, post-analysis and post-test options, lock and manifest hashes matched their respective Git blobs. All 626 projection entries on each side still matched their recorded values.

| Observed case group | Result |
| --- | --- |
| Original suite, before and after | 61 matching identities passed on each graph |
| Analyzer, before and after | The same 231 unique six-field diagnostic tuples at the same paths and locations. Both exited 1. |
| Workout completion and lifetime | 15 ordinary and 95 lifetime cases passed |
| Statistics edits and deletion, then feed pagination | 185 and 9 passed |
| Mobile supplements | 4 U4, 8 feed ambiguity, 2 timer, 1 append lost reply and 13 focused cases passed |
| Interview, external provider, screens | 24 interview, 1 external runtime and 4 screen cases passed. External static analysis exited 0. |
| Public caller negative | Canonical consumer exited 0. The same caller with the deliberate parameter rename exited 254 with the expected missing `weight_goal` diagnostic. Forwarder compilation exited 0. Its file-name lint remained visible. |
| Paired path and banner | The same four cases passed on each graph, covering the two platform modes and banner failure/owner disposal. The independent plugin review separately covered its 18 cases per graph. |
| Supplemental public compatibility | 78 archived named cases passed. Static consumers retained the archived diagnostics. |
| Supplemental route | 90 archived named cases passed, including receiver-level comparisons for all 90. |
| Supplemental overlap | 33 archived named outcomes passed in the original 25 isolated commands, including nine paginated outcomes. |

The supplemental tests used three fresh, sanitized U3 projections of the exact product with the candidate Flutter and Dart SDK, the enforced product lock, offline cache and synthetic input manifest. Commands were `python3 -B extract.py`, `python3 -B project.py GROUP 944b764ec7e7b0bb152de747197760f66639c302`, `python3 -B GROUP.py GROUP` for each of route, compat and overlap, and `python3 -B evaluate.py`. The archived fixture members and historical outputs were read from Git. The app's production library inputs stayed byte-identical in each projection. The isolated scratch copies introduced observation-only derived libraries and generated tests. Exact per-command arguments, receiver comparison and raw output hashes are in the supplementary receipt.

The wire audit by reviewer `/root/hosted` checked the HTTP/SQL evidence on independent synthetic PG12 and PG19 installations. It covers two historical clients and one current client, ten client observations and seven SQL snapshots per engine. This session verified their published audit and report bytes. Reviewer `/root/path_product` checked 239 lock entries, old/new package archives, the inverse tree and version/advisory dispositions. This session verified the graph archive, audit and report bytes. The 16 newer published packages, nine resolver-upgradable entries and native advisory coverage retain the dispositions in that review.

Local product verdict **PASS with the supplemental archive**. Score 100/100 for this completed local product scope, with 25 each for source and analyzer integrity, historic suite reconciliation, independently replayed controls and accurate qualification boundaries. Publication review, hosted native output and physical/provider/release qualification are separate. This review read the author's original machine outputs and executed the additional 201 local cases. It did not run a second copy of all author suites or repeat either database rehearsal.

All 90 receiver outcomes matched their historic records apart from 31 permitted integer workout-duration clock differences of at most one second.

| Local receipt | SHA-256 |
| --- | --- |
| local-audit.json | `11871a966c3c60349c3f2e96a5b8611aba45ccbb1997c6b40e1d0b2c9f7bfb96` |
| prior-regressions.json | `c922e64aead067c0594e0d1dacea133b3ce4ebe225d0a49ef94b9980bd295802` |
| local-verification.tar.gz | `b62c10ae08e5dba29276fdfe956ca5fd4c6cf3098c3da09391f701bfd6c8c433` |
