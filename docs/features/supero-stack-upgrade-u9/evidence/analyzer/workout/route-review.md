# Independent full-page workout runtime product review

Reviewer session `/root/product_review` inspected and replayed product `81c9b73a501ae8c9cd4793bec30aaaa15e70a485`, Flutter tree `56c457ff2fe789359f763de586a46d470710ccab`, against published control `4ab33ae6338b98646382c72388f214e4b96ad91a`. The runtime plan SHA-256 is `9864bd62be8b3d23f0af3491b0f28b8706130e9488e6aa092725d4e36278d0a8`, public compatibility plan SHA-256 `cae3fc7dbf3194cb3cdb4dd87eee5f3828228ea9911d080ee059f7a434beecc7`, ordinary finish plan SHA-256 `8de9bc845a40bf4cf6ac694a5de986e033afe61d38bb77709d45316c95f08925`.

**Verdict. Approved, 100/100 with zero deductions and no remaining finding in this scope.** The exact two suites yielded 90/90 successful cases and zero skips. The original 61 tests passed before adding this verifier. The normal tracked analyzer returned 233 infos and exit 1.

## Findings and reviewed behavior

- **High, virtual catalog and workout reads.** A valid old-interface override schedules `await super.getdata()` on a subsequent event and either returns the scheduled Future or returns immediately. The final product publishes valid delayed native catalog/workout/history values for both styles, and rejects retired-session results. Both detached publication defects reported on 393f592e are resolved on this revision. The synthetic receiver records exact callback identities, delayed request count, returned values, native session generation and cache contents. Each source starts from the same concrete app path, unchanged owner, complete catalog or workout and frozen earlier body.
- The 12 supplemental override cases use the actual mounted ExStart or App-program finish, a real delayed timer callback, both history reads, and real repository GETs. They cross three read categories (own/all history, catalog, workout), live or retired durable sessions, and returned versus detached futures. The history overrides use the original public getdata/getHistorydataAll. Each selected virtual callback and single timer stop is counted.
- The prior 74 full-page checks cover all five real entry variants, ordinary/empty/rejected history, route and overlay ownership, durable/local changes during reads, same-identity restart, input changes, shared/independent requests and early feedback. Fifteen public-draft cases verify an equal replacement before confirming sends zero writes and that a replacement list or in-place edit made after POST survives untouched while eligible history is refreshed. These same 74 cases passed on this product.
- **Existing baseline qualification.** EachExercise's unrelated pre-finish cardio renderer logs its specific notify-during-build assertion on the tested debug VM. The verifier records that exact stack, forwards other Flutter errors and compares actual post-render selections.

## Consecutive identical writes

Four additional controls hold an earlier detached GET, then perform a second catalog recording through the public mounted State or a complete second App-program workout. Both dispatch a second PUT with byte-equivalent serialized document contents. Releasing the stale GET before the new PUT acknowledgement, or after the newer GET publishes marker 888, never makes its obsolete marker 777 visible. The later GET publishes 888 exactly once. When there is no newer writer, each valid live detached GET publishes its returned document. A preliminary version of the new catalog harness invoked Flutter's guarded expect from the asynchronous transport callback during a guarded pump. The final replay uses a direct host equality check that rejects every address other than 127.0.0.1. Both release orderings then completed for both documents.

## Evidence and boundaries

The independent command was `candidate8/run flutter test --no-pub --machine --concurrency=4 test/override_workout test/route_cases test/delayed_workout test/extra_routes test/public_draft`. I also ran the same wrapper with --concurrency=2 test/supplant_workout. The replay archive contains 90 test entry files and seven support fixtures. Extract it at the tracked U3 offline Flutter projection root with synthetic_profile.dart already present. Each case has its own test isolate. The ordinary frozen projection, analyzer and original suites were executed first via `python3 -B measure.py candidate8 81c9b73a501ae8c9cd4793bec30aaaa15e70a485`. Synthetic storage and native channels, intercepted package:http transport, real provider bindings, full page controls, nested Navigators and summaries are all within scope. The signed-in App starts on its initial loading shell with the unrelated version reply held. Old-interface standalone consumers, full-document ordering/pagination, hosted platform artifacts and field release gates require their separate assigned reviews.

| Artifact | SHA-256 |
| --- | --- |
| Four superseding-write cases | `c0843b3a9fe39c125d9efb5d18c3037573ed38f729d33bffa7a4d20fe5f47d56` |
| Raw machine output for 86 cases | `b630da11b86ada6a7b537ed2dec9e33e8cdcbe1405070c953bd8d266dfd41e0b` |
| Source, fixture, receiver wire and case manifest | `7baf9b358d481558760b990c7181a25e84a23a886028b554224d1a6c2217e913` |
| Replay archive | `7f513166609578bdfc74a99df777fd5920b39e042c42d2d8387fe085cc8c508e` |
| Original tests, analyzer and projection receipt | `f8eb9120f24902050222ec5cad289b2857de0c90eff3c103ff5ae366d082fa4e` |
| Supplemental override fixture | `2a7c49a5caefa71ba5b3feeb0922313c9c5eff057f200885db20cda3b6252a30` |
| Earlier public-compatibility report | `8bd06ea59e9c4d2e039ddeebda0955c834dcf7775e7ea9e04fef86e96ee5a7c5` |
