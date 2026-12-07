# Independent review of the private-field plan and analyzer control

Session `/root/member_plan_review` reviewed `69d55f591df640b3fc97ee85aa26ecdeafc3a9d5`, tree `dc6e5b140cc44c1e2b4ed9aa2e21a6b93d398ada`, on issue #14. It adds exactly the three files below to the published control `440069ef1474013cf0d1acd69ecf61d728636049`.

| Input | Raw SHA-256 |
| --- | --- |
| plan.md | `a62ac7e71139c515d5fb1d1e32baa1b5fca83831a5b9cc2f0ae3249dc029f8fa` |
| fields.json.gz | `18a69d088fa9da78008f7dc4f4da8aa2d0ce701ce6711a0f45443829dcdd276e` |
| control.json | `a1c167a18d370fbab304fd9c2a3f8136dfed16440410908321d3a9a7f8cb60c4` |

**Verdict. Approved for the specified 93 substitutions.** No severity-ranked findings, deductions or open pre-edit blockers. Score 100/100 across control reproduction, exact field scope, source contracts and candidate acceptance criteria.

I extracted the allowlisted U3 projector from Git into a separate scratch checkout and used the frozen SDK and offline cache. `flutter pub get --offline --enforce-lockfile` exited 0. It changed the scratch analyzer options to SHA-256 `566e00492c17d5216aabf65c0a3f2f968d141e8ee982742e752cb2a9496db8cb`. I restored the Git blob and compared its bytes before and after analysis and the ordinary tests. The tracked hash was `8d5495befc5cfbf19180cf122f6884f8337e2b26371c2445602df41fe547ed62`. `flutter analyze --no-pub` exited 1 with all 264 published location/severity/rule/message tuples, each an info. `flutter test --no-pub --machine` exited 0 with all 61 original named outcomes successful and zero skips. All 625 projected inputs matched their original hashes afterwards. I verified the previous native receipt's input digests, tested product ancestry, identical Flutter tree and hosted run/job attempt identities and conclusions through the GitHub API.

I resolved every occurrence of each private spelling in its own library using the Dart analyzer. The 16 declarations, 55 getter reads and 22 plain setter writes match every planned coordinate and AST context. Each write binds through the assignment's writeElement. Every field has type dynamic and every accessor has an implicit receiver. Each name belongs to a single-unit library. There are no extra occurrences in those libraries and no same-library collisions with the proposed names. The separate each_plan.dart field is outside the batch. The selected tokens exclude the two public pagination labels, repository URL values, public filter accessors, provider lookups, dynamic method selectors and string keys. All sixteen diagnostic indexes select the matching private spelling and coordinate in the 264-tuple list.

The plan requires exact source reconstruction, candidate re-resolution, one-to-one diagnostic mapping with 16 removals, all ordinary and supplemental cases, hosted native exercises, fail-closed qualification and independent evidence review. This pre-edit gate establishes no candidate result. Physical devices and signing, test providers, strict resolution, operational/restore/load and auxiliary release requirements retain their prior status.

Independent scratch evidence lives in `scratch/u9-field-control-review.NjjMaBwG`. The independent control, named outcomes, occurrence set, native metadata and command hashes are in `control-independent.json`, SHA-256 `7ddbc2c35dce2caf23ecc17d51c12d7638419cea734e5ee64fc929c2c519a4c5`. The independent accessor ledger is `resolved-fields.json`, SHA-256 `a99ee2952347910e66fd85903b542b29db6b02855bc7f4c38422a0a5b968ef6e`.
