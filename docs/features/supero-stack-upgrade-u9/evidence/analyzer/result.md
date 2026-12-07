# Flutter analyzer source remediation

U9 qualification is **BLOCKED**. On product `c9d43ad86ab872b4d5ca0bb048e6c5a442263d24`, the default analyzer exits 1 with 296 infos, zero warnings and zero errors. The original 61 ordinary tests, the 15 U4/U9 mobile supplement cases and thirteen focused cases passed with zero skips. The current candidate contains 2,204 fewer findings than the control. Each surviving occurrence maps to a reviewed control occurrence. [Exact batch commands, hashes, outcomes and location maps](batch-receipts.json.gz) · [Supplemental test identities](mobile-replay.json)

## Reproduce the comparison

The control was `2c9c69ba1d7e968e5df4bac08b67b934a06e95a2`. Each batch used the U3 synthetic projection generated from its immutable Git commit, with a new checkout and verified projected lib bytes. The system ran Flutter 3.50.2 (framework `7ba05ddf9b7af365a5d690bd7c42718d74a17a75`) and Dart 3.14.2. The local executable was `/Users/chanwook.lee/PJ/sdb_trainer-issue-5/.u0-runtime/flutter-3.50.2/bin/flutter`; executable hashes are in each receipt. The run copied a previously populated cache into the lab. Dependency resolution and tests used an isolated home, temporary directory and a sandbox permitting loopback and local sockets. Native CI uses its own fresh public fetch and synthetic configuration. [Plan and independent baseline review](plan-review.md)

1. In a disposable no-checkout Git clone, run the tracked `docs/features/supero-stack-upgrade-u3/evidence/prepare_ios.py` via Python with the full product commit. From its flutter directory run `flutter pub get --offline --enforce-lockfile`, `flutter analyze --no-pub` and `flutter test --no-pub --machine`. All 20 ordinary executions, including the control, passed the same 61 identities. The SDK made its existing, recorded analyzer-options migration only in the projection. The product test, manifest, lock, analyzer settings, native projects and workflow inputs retain their original Git object IDs.
2. Reproduce the 15 mobile supplements using the exact arguments and identities in mobile-replay.json. Stage the four U4 evidence fixtures and the U9 append-lost-reply fixture in the projected test directory. The feed and timer modes use the tracked tests. Copy the eight analyzer evidence test files into the isolated test directory for the separate thirteen-case invocation. Run ordinary analysis and tests before adding supplemental fixtures.
3. Each row of diagnostic-occurrences.json.gz contains a path, one-based line, column, severity, rule and full message. Its outer keys match the batch column below. Entry `i` of each batch receipt's comparison indexes the previous batch location list for candidate occurrence `i`. Nineteen pairings required inspection. Four form-data constructors lost their leading new token, one height/weight expression moved and fourteen filename findings remained anchored at 1:1 after an import was inserted. The maps are one-to-one. The bindings archive carries checked declaration names, kinds, types and reference positions. [All occurrence lists](diagnostic-occurrences.json.gz) · [Resolved declarations and references](binding-checks.json.gz)

| Batch | Product commit | Warnings | Infos |
| --- | --- | ---: | ---: |
| control | `2c9c69ba1d7e` | 26 | 2474 |
| limited | `69cddc489e04` | 17 | 2356 |
| warnings | `16dbfa3d74c9` | 2 | 2346 |
| scale | `20d0de529555` | 2 | 1859 |
| data | `5010a0a1c9d1` | 2 | 1443 |
| views | `4d7b2a9d9eb8` | 2 | 861 |
| weight | `bc6643982594` | 0 | 859 |
| weightcheck | `cc859ad4d31b` | 0 | 859 |
| names | `540a37579b51` | 0 | 671 |
| syntax | `1347e1b43405` | 0 | 553 |
| logging | `feb49d83c056` | 0 | 456 |
| paint | `bc1a0efb4f85` | 0 | 395 |
| private | `6e550ad07699` | 0 | 368 |
| mounted | `57153afceb3d` | 0 | 340 |
| boundary | `de38690ff890` | 0 | 333 |
| responses | `326cda4e1c27` | 0 | 324 |
| share | `378c2a65170a` | 0 | 314 |
| strings | `25586c981cc2` | 0 | 300 |
| bindings | `af95d62016af` | 0 | 296 |
| confirmation | `c9d43ad86ab8` | 0 | 296 |

## Behavior and regression controls

- The limited SDK pass used the nine independently planned rule families. Later syntax fixes used use_super_parameters, prefer_collection_literals, prefer_const_constructors_in_immutables, curly_braces_in_flow_control_structures, prefer_if_null_operators, prefer_final_fields, empty_statements and avoid_returning_null_for_void. Both used `dart fix --apply --code=<comma-separated rules>` in the synthetic app. Each promoted change came from a reviewed lib hunk, followed by a fresh projection of the committed product. Explicit casts in the later string batch preserve the old checks on dynamic String operands.
- Provider lookups, the awaited version check and the notification list's nullable sentinel remain active. Private helpers removed from the navigator, exercise and program download screens had no registered callers. Dart's analyzer resolved 777 previously untyped declarations as dynamic before and after annotation. The binding passes checked file-local references and retained serialized keys. [Independent intermediate replay](interim-review.md)
- A real weight-entry dialog exposed a faulty intermediate change. At `bc664398` a typed wildcard discarded the runtime check and admitted a write after a previous measurement became null. The explicit numeric cast at `cc859ad4` restored the original TypeError and zero writes in that case. The valid case records exactly one pair and opens no second dialog. The first author fixture registered a notifier under the wrong generic provider type; it was corrected before measuring the product. [Weight-entry outcomes and raw-log hashes](contract-checks.json)
- The notification screen's deferred pop threw after disposal on the previous product. A denial reply through the notification permission channel also attempted to show a dialog using a disposed context. Both controls failed their stale case and passed their active case. The final fixtures reproduce the schedule, observe the active outcome and require no stale navigation. The route change preserves the recorded provider pop bookkeeping. Real provider and device behavior retain their separate gates.
- Independent review found that the workout discard dialog outlived its editor. Confirming the detached dialog called both the workout restore and search update on shared providers. The new callback captures the opening routine and checks that its screen is still mounted before applying the result. The three-case fixture observes the active confirmation restoring the intended routine once and returning to the workout list, dismissal retaining the editor without writes, and a late confirmation leaving the replacement screen and its providers untouched. Only late confirmation failed on the previous product. [Independent rejection](discard-review.md) · [Control and corrected observations](contract-checks.json)
- Fixed text scaling matched the old rendered sizes for all 21 factors under a different ambient scale. Paint probes covered rounded alpha, SVG source-in filters, matrix scaling and button state. Diagnostic messages retained synchronous console delivery. The share probe checked platform arguments, file order, popover origin and results through a recording receiver. The remaining physical share, picker, authentication and push flows require authorized devices and test accounts.

## Remaining analyzer findings

- non_constant_identifier_names — 154
- avoid_unnecessary_containers — 36
- library_private_types_in_public_api — 32
- file_names — 27
- deprecated_member_use — 13
- use_build_context_synchronously — 12
- camel_case_types — 6
- sized_box_for_whitespace — 3
- constant_identifier_names — 3
- avoid_types_as_parameter_names — 2
- depend_on_referenced_packages — 2
- unrelated_type_equality_checks — 2
- no_leading_underscores_for_local_identifiers — 2
- use_key_in_widget_constructors — 2

Three isolated compatibility controls explain why the default gate remains open. At flutter/lib/src/model/userdata.dart:110 and :116, the unchanged Dart consumer of BodyStat accepts the published weight_goal named argument and round-trips the wire key. Renaming only the Dart identifier preserves the JSON key but makes the old consumer fail compilation with exit 254. A compatibility export at flutter/lib/navigators/exSearch_navi.dart:1 compiles the old import and still produces FILE_NAMES. Declaring the already resolved path_provider 2.1.6 directly clears the imports at flutter/lib/pages/feed/photo_editer.dart:10 and flutter/lib/src/utils/feedCard.dart:6 in scratch; the resulting lock changes its classification from transitive to direct main. A compatible API migration decision and permission for the dependency declaration/lock change are needed to take those paths. The uncertainty about path_provider was resolved without changing the product graph. [Reproducers, compiler output description, lock hashes and exits](contract-checks.json)

Other rows still require engineering evidence. Twelve async locations in workout-history, interview and statistics callbacks interleave navigation with follow-on provider updates after an accepted write. Qualify the current session, late reply, replacement screen and intended effects before changing these callbacks. Thirty-two public returns expose private state types. Erasing the return type can hide public state members from inferred callers. The remaining layout wrappers, legacy theme colors and scaling behavior need screen-level comparisons; the dynamic opacity path retains the pinned SDK's input checks. The two widget constructors already accept and discard a key, and the signup gender checks currently compare a boolean to an empty string. Forwarding an ignored key or requiring a new explicit selection changes current behavior. The compatibility controls do not establish that every remaining info needs an owner decision.

## U9 decision and rollback

G0 preconnection controls and all eleven qualification-checker tests passed locally. `python3 -B scripts/u9_gate.py` exited 1 on the changed product. The matrix in the parent result remains bound to its earlier product. On this run, public Firebase Admin 7.8.0 still requires HTTPX 0.28.1 and PyPI still lists HTTPX 0.29.0. The strict Python pair, live provider/device and signing evidence, representative PostgreSQL recovery and approved RPO/RTO/write interruption, representative performance, advisory dispositions and auxiliary use/exclusion remain open. The existing intermediate HTTPX choice only covers its recorded scope. [Published package receipts](contract-checks.json) · [Operations and recovery handoff](../../recovery.md)

For a source rollback, revert the product commits in reverse batch order on a review branch. Treat weight and weightcheck as one unit so a rollback never selects the rejected wildcard. Restore the control's product and protected hashes, then replay ordinary, supplemental and native checks. The product batch adds no persistence migration. The existing stack rollback rehearsal and reconciliation after new writes retain their own acceptance criteria. Release readiness and PlaySpec implementation remain open.
