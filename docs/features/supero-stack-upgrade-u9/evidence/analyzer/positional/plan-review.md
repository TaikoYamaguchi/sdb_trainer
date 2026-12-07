# Independent review of the U9 positional binding plan

Session `/root/g3_plan_review` approves the plan and tracked-configuration control, 100/100. No severity-ranked findings or deductions remain for this gate. The review target is `e61ecc3a4be3f762972759ab761b8744adf95b40`, tree `0d2718c1beade05777eab1aa685a21dd094d4bae`. Compared with published control `5fa7244411fc08cb1e0d728246bd7d8ea3f0f3c1`, the plan revision adds only three evidence files.

| Reviewed input | SHA-256 |
| --- | --- |
| plan.md | `5ae361b38a466f636ab9dea7fd968c5305d1ac0bc8b84d776fa5cc17a01fb183` |
| bindings.json.gz | `de01c1d7fc1228b1bd77056e92aaa5717c8ef1443401ada741651a8fc38f253b` |
| control.json | `54c1921b6150c242a151bb38ab4cb9017132a6ddc44752cde192c68966b22d57` |

## Control and binding audit

In a separate empty PJ scratch checkout I extracted and executed the U3 projector at the control revision and used the frozen 3.50.2 Flutter SDK with a loopback-only sandbox and offline cache. `flutter pub get --offline --enforce-lockfile` exited 0 and migrated the projected analyzer options to `566e00492c17d5216aabf65c0a3f2f968d141e8ee982742e752cb2a9496db8cb`. I restored the Git blob in scratch. Byte comparison immediately before and after `flutter analyze --no-pub` and the ordinary suite confirmed tracked options `8d5495befc5cfbf19180cf122f6884f8337e2b26371c2445602df41fe547ed62` and lock `e72312efe9b625cddfab31eef43d09836e5cc083a2fd50f0526a8572e4d23bab`. Analysis exited 1 with exactly the same 296 six-field occurrence tuples as the archived confirmation, all infos. `flutter test --no-pub --machine` exited 0. I matched all 61 expected named identities and checked outcomes and skips individually. All 625 projected input hashes matched after the suite.

I resolved all 156 target declarations against the control with the Dart analyzer. Every ledger index points to the matching control occurrence. The selected 27 positional formals and three locals have exactly 64 resolved reference tokens. I independently matched every reference coordinate, type and enclosing function type, checked each proposed name against tokens in its enclosing function, and checked bare assignment targets. There were no name collisions or bare writes. The three nested minute, second and hour bindings each refer to their correct numeric calculation and Korean display suffix. The two underscore examples have positional callers at app.dart:88 and routinetime.dart:118. Member selectors, dynamic fields, argument labels and literal segments are outside the exact edit set. The 126 retained declarations resolve to 89 public fields, 16 library-private fields, 13 methods, five top-level variables and three getters. Public compatibility probes stay with their measured evidence. Private fields carry a separate selector/write audit requirement should a subsequent batch touch them.

The proposed candidate gate requires a one-to-one mapped survivor comparison and zero new diagnostics. It also requires post-edit reference/type/caller verification, all 61 ordinary plus 15 mobile and 13 focused outcomes, actual hosted Android/iOS results, G0/checker outcomes and independent candidate review. This pre-edit gate makes no candidate or U9 acceptance claim. Missing device, signing, provider, operational, auxiliary and other release inputs retain their existing gates.

## Independent evidence

Reviewer scratch directory `scratch/u9-g3-review-590a80.IF8u0e9X` contains `control-independent.json` (argv, exits, raw stdout/stderr hashes, all tuples and test IDs), SHA-256 `780dcacb20e40bc5e5371406c2eba983290129cc644885690093536c11b0f7fc`; `classified.json` for the 156 declarations, SHA-256 `f716a2fea6f9050fb6e35d4dbf45a46b0f172711bef786ec3ad9cd21d751bf72`; and `candidate-plausibility.json` for the 30 selected declarations, signatures, assignment and collision checks, SHA-256 `70ba26087ded915344d71873956284a5e733698fc2cd181a858a1bbd81f5dddd`. Native builds, candidate changes, supplemental tests and physical/provider paths were outside this pre-edit review.
