# G3 Flutter analyzer on the December 16 lock

**The analyzer still fails.** The default command exited 1 with 194 infos, zero warnings and zero errors. The [independent product review](product-review.md) confirmed all 37 removals and no new occurrence. U9 remains blocked. The existing qualification matrix retains its original candidate binding.

| Exact revision | Scope | Infos | Unchanged tests |
| --- | --- | ---: | ---: |
| 8a0d66601ff5c1d5c17fb539a887d62bd8e98d6f | [Fresh control](control-review.md) | 231 | 61/61 |
| ef203426eac2013a967bb81eeee6c664f740630c | 32 factory return annotations | 199 | 61/61 |
| 3d0297919898beb82e421bec76e37a86ee048fe6 | Four private type spellings | 195 | 61/61 |
| 14179043e3977a947bb36890bd117e2eb77bf829 | Flexible title alpha | 194 | 61/61 |

[Step 5 report](plan-review.json) · [Plan](plan.md) · [Control archive](control.tar.gz) · [Batch evidence](local.tar.gz) · [SHA-256 index](local-members.json)

## What changed

All 32 createState overrides still return fresh instances of their concrete State classes. Public typedefs supply names for the previously inferred return types. The constructors are now library-private. This adds 32 type names to the importing namespace. The [resolved audit](audit.dart) and original consumers found no collision. A scratch widening to State<T> broke four external reads across wantKeepAlive, item_map and ref_exercise. In each candidate all typed tear-offs resolved and all 32 attempts at direct construction failed with NEW_WITH_UNDEFINED_CONSTRUCTOR_DEFAULT. The [factory test](factory_test.dart) checks allocation, mutable state isolation and a mounted widget through same-key replacement and disposal. Four private class names now start with capitals after the underscore. Their debug strings change. No tracked caller selects behavior by these strings.

The title retains the pinned dart:ui implementation's positive branch, null assertion, debug range assertion and rounded eight-bit alpha. See painting.dart lines 336–347 and Cupertino colors.dart lines 1209 and 1222 on framework 493b58a7. Both methods delegate to the effective color for the Cupertino implementation. No custom override was found in the app. A third-party color overriding only withOpacity could differ. The [widget probe](appearance_test.dart) covers zero, fractional and full alpha on one mounted element. The original SDK optimized the assertion text away. The first fixture failed two message checks. Its raw output is old/logs/ui. The corrected fixture recorded both stacks. Values 1.01 and positive infinity reached Color.withOpacity at painting.dart:346 on control and the local range assertion on the final candidate. Negative and NaN values fail earlier in the debug settings constructor. NaN also fails the positive comparison.

## Why 194 locations remain

The candidate occurrence list in local.tar.gz is indexed from zero. Each ledger.json entry references that list. The corresponding mapping.json in each batch pairs unchanged source lines by index and lists each removed source expression. The [source consumer](selectors.dart) and [runtime fixture](selectors_test.dart) compiled on both endpoints and exercised the five late-bound methods.

| Count | Constraint and observed consequence |
| ---: | --- |
| 115 | 110 nonconstant names, three constants and two public class names. The resolved declarations include 90 public selectors, ten inferred state selectors, eight top-level bindings, five dynamic callbacks and two public types. No declaration is local to a function. Changing an identifier can break a Dart caller even if JSON keys stay unchanged. The old weight_goal consumer constructed BodyStat, read its field and verified the toJson key. It did not exercise fromJson. With the name changed it exited 254. |
| 27 | Existing package URIs compile. Deleting them breaks imports. The tested forwarding export retains FILE_NAMES on the old path. |
| 39 | Removing 36 child-only Containers or replacing the three width wrappers changes required ancestry. The focused comparison preserved the child rectangle but replaced its element and removed its Container ancestor for unconstrained, 120 and 20 widths. These probes establish a structural change. They do not establish a visible regression on each screen. |
| 2 | Indicator and myFlexibleSpaceBar accept and discard keys. Both yield null in the fixture. Forwarding the key changes element matching. Indicator even accepts a non-Key argument. |
| 10 | The custom light and dark navigation colors occupy ThemeData.indicatorColor. The SDK interpolates this slot separately at theme_data.dart:2085. TabBar chooses the tab theme or a default at tabs.dart:1599. Moving the value changes the tab fallback and leaves the existing getter different. The fixture compares both slots and interpolation. |
| 1 | ProgramDownload measures five lines with a linear estimate. In the [nonlinear screen test](../screens/program_overflow_test.dart) the short sample fits at the estimate but overflows with the ambient scaler. The longer sample retains its expand and collapse affordance. The SDK getter delegates to another deprecated estimate getter. |

Any further change must preserve the old caller, URI, widget and display contracts or obtain a scoped migration decision. No ignores, analyzer options, original tests, dependencies, storage formats, wire labels or CI rules changed.

## Commands and rollback

The work ran in PJ/scratch/u9-6d68d5e2. Archive paths refer to that run. Use an empty scratch destination, the recorded SDK and an offline cache populated for the pinned lock. The original runner uses macOS sandbox-exec with external connections denied. The logged run commands and per-test IDs are in the receipts.

1. For each row ran `python3 -B measure.py <control|state|private|candidate> <revision>`. The runner invokes the U3 prepare_ios.py in a no-checkout clone, `flutter pub get --offline --enforce-lockfile`, restores the Git lint bytes, then runs `flutter analyze --no-pub` and `flutter test --no-pub --machine`. The receipt hashes the tracked options, lock and manifest around both commands. No skips. Applied the intended changes only to the matching tracked source. Ran `python3 -B reconcile.py <batch>` to compare projected bytes and all path, coordinate, rule, severity and message tuples.
2. Ran `sh ast <arm> audit.dart <arm>/occurrences.json <output>` using the SDK tools package configuration. The control contains 143 app and test units. Later audits also include the separately staged fixtures. `python3 -B focus.py <arm>` invokes the factory test and positive and negative Dart analyzer consumers. `bash appearance.sh <arm>` and `bash selectors.sh old candidate` run the other focused widget tests. Diagnostic controls were staged only after the ordinary suite.
3. Ran `python3 -B inverse.py` using an isolated Git index. Starting at 14179043, reversed each of the five binary diffs through the plan and review commits with `git apply --cached -R`. Each `git write-tree` matched its exact parent, ending at the measured 8a0d6660 tree. For product backout revert 14179043, 3d029791 and ef203426 in that order, then repeat the control with the unchanged lock. This is source recovery only.
4. Ran `python3 -B scripts/u6_rehearsal.py negative`, `python3 -B scripts/u8_rehearsal.py negative` and `python3 -B scripts/tests/test_u9_gate.py`. All 64, 12 and 11 cases passed. `python3 -B scripts/u9_gate.py` exited 1. G1 and G3 fail and thirteen groups are blocked. The registry snapshot confirms Flutter 3.50.3 and Dart 3.14.3. PyPI still reports Firebase Admin 7.8.0 requiring HTTPX 0.28.1 while HTTPX 0.29.0 is published. The engineering selection remains unchanged.

## Expanded caller regression

[Independent evidence review](evidence-review.md) · [Raw executions and drivers](expanded.tar.gz) · [Member hashes](expanded-members.json)

All 653 executions across 53 commands matched the previous transitive candidate by suite filename and test name, without skips. This includes the 61 ordinary passes on 14179043. Groups overlap. The new factory, appearance and selector probes are counted separately. All five extra projections recorded the final product SHA and the same 626 input hashes. No original test file changed.

- Ran `python3 -B project.py <arm> 14179043e3977a947bb36890bd117e2eb77bf829` for regression, extras, compat, route and overlap. Each enforced the offline lock and restored tracked options. The first arm uses the measured candidate receipt for revision metadata. Each arm retains its own projection receipt.
- Ran `bash regressions.sh <absolute-regression-projection>` with the previous path-provider drivers. The 361 passes include 110 workout cases, 185 statistics and deletion cases, nine pagination cases, 24 interview cases, one external consumer, four screen checks, 15 supplements including the loopback lost-reply multipart case and 13 earlier focused cases.
- Ran `bash extra.sh extras` for 18 plugin tests, four path and ad cases, five boundary cases and three sharing cases. Ran `python3 -B contract.py 14179043e3977a947bb36890bd117e2eb77bf829` for the public spelling and forwarding controls.
- Ran `python3 -B compat.py compat`, `python3 -B route.py route` and `python3 -B overlap.py overlap` for 78 compatibility, 90 route and 33 concurrency and ordering cases. The last group uses 25 separate commands. The static former-interface consumer also emitted two user_email fixture infos and exited 0. These fixture results are separate from the app analyzer.
- Ran `python3 -B extended.py` to compare all raw identities with the archived previous candidate, check the projected inputs and index the evidence. The recorded drivers refer to machine-local paths. For the contract replay, unpack the [eight original fixture files](contract-inputs.tar.gz) under a scratch directory and set the driver’s hist variable to that directory. The consumer and model inputs are isolated copies. The matching prior fixtures and argument lists are in the [transitive local archive](../../transitives/local.tar.gz) and [plugin archive](../../transitives/plugins.tar.gz).

No backend suite, API import, database, broker, service, store, deployment, signed device, real provider, representative recovery, staging load, scanner or auxiliary data command ran in this source-only batch. Existing server, service and field observations retain their own revisions. Production access and merge are outside scope.

## Hosted results

[Android and iOS results, failed attempts and qualification](hosted.md) · [Independent review](native-review.md)
