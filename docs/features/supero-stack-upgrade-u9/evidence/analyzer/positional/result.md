# Flutter binding regression on 67aed03d

The tracked default analyzer reported **264 infos**, zero warnings and zero errors on `67aed03d9afc34b1e449504b4297a0ba9aee8ece`. It exited 1. All 61 original tests, 15 mobile supplemental cases and 13 focused cases passed with zero skips. All 264 surviving diagnostic tuples map to a unique occurrence on the published control `5fa7244411fc08cb1e0d728246bd7d8ea3f0f3c1`. [Command arguments, exits, named outcomes and hashes](verification.json) · [Location and binding comparison](comparison.json.gz)

| Default analyzer | Control | Candidate |
| --- | ---: | ---: |
| Nonconstant identifier names | 154 | 126 |
| Leading underscores on local identifiers | 2 | 0 |
| Parameter name matches visible type | 2 | 0 |
| Other occurrences | 138 | 138 |
| Total | 296 | 264 |

## Source and caller evidence

The product commit touches 15 files under flutter/lib. It renames 27 positional parameters and three locals, including all 64 resolved references. Reconstructing both Git and projected bytes from those 94 token substitutions reproduced every edited file. The Dart analyzer resolved the same types, enclosing function signatures, reference contexts and mapped positions. The 55 invocations of the affected selector spellings in lib and test retained their positional argument counts, receiver types and available static resolutions. This inventory includes unrelated declarations with matching spellings and dynamically dispatched calls. [Exact approved scope](plan.md) · [Independent control and plan review](plan-review.md)

The version alert and chronometer still receive the arguments from app.dart and routinetime.dart in their original positions. The feed's nested callbacks use distinct minute, second and hour locals, including the original Korean time suffixes. Repository constructor labels such as user_email, dynamic property reads and all other bytes outside the bound tokens were preserved. The remaining 126 naming rows include 89 public fields, 16 library-private fields, 13 methods, three getters and five top-level variables. Each row includes the reason for retaining its declaration. [Binding ledger](bindings.json.gz)

The pre-edit ledger at `e61ecc3a4be3f762972759ab761b8744adf95b40` recorded the first diagnostic at each declaration coordinate. Two coordinates have two diagnostics each. At feed_friend_dislike_edit.dart:197:41 and friendProfile.dart:407:41, the naming rows are zero-based control indexes 42 and 55. Indexes 41 and 54 are the separate type-name diagnostics. The corrected ledger updates these two pointers. The approved declaration coordinates, replacements and references still match every source edit. The comparison records all four removed rows separately.

## Independent mobile and native verification

Separate sessions replayed the tracked control, checked both corrected ledger pointers, and verified the candidate's local and hosted results. The Android product built the release APK and AAB and passed API 24 first and cold launches. API 30 CBC passed the 121→122 upgrade on attempt 1. GCM attempt 1 stopped before installation with a guest Wi-Fi service broken pipe. The unchanged retry passed all eleven upgrade assertions. The iOS build passed all 61 named tests and verified the simulator and unsigned arm64 device Runner.app. Physical installs, distribution signing and external providers remain open. [Pointer correction review](pointer-review.md) · [Mobile replay](mobile-review.md) · [Native job and artifact review](native-review.md)

## Verification and rollback

The U3 allowlisted projection used Flutter 3.50.2 and Dart 3.14.2. Run `flutter pub get --offline --enforce-lockfile` in an empty synthetic projection, restore analysis_options.yaml from the selected commit, then run `flutter analyze --no-pub` and `flutter test --no-pub --machine`. The tracked analyzer options SHA-256 was `8d5495befc5cfbf19180cf122f6884f8337e2b26371c2445602df41fe547ed62` immediately before and after analysis and after the ordinary suite on both revisions. The original input hashes also matched. Stage supplemental fixtures only after this comparison. The receipt lists each invocation, fixture hash, case identity and result. [Control](control.json) · [Candidate and supplemental suites](verification.json)

Three disposable compatibility probes were replayed. The original BodyStat consumer compiled and checked its wire key. Renaming the Dart field and named parameter in the isolated model made that same consumer fail with exit 254. A legacy import through a forwarding export ran successfully and its filename still triggered FILE_NAMES. Declaring the existing path_provider 2.1.6 directly in a separate projection changed its lock classification and removed exactly the two dependency findings. That experimental analyzer result was 262. The product uses its tracked manifest and lock. [Probe commands and hashes](verification.json)

The local U6 and U8 preconnection commands and all 11 checker tests passed. The candidate qualification command and its hosted equivalent exited 1. The historical matrix has 19 passing groups, two failures and 13 blocked groups. It also withholds qualification for changed product inputs and pending candidate-wide independent review. The strict Python pair remains incompatible in the recorded PyPI lookup. HTTPX is 0.29.0 and Firebase Admin 7.8.0 requires httpx[http2]==0.28.1. [Hosted qualification](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47852924923/job/146746096512) · [Local gate outputs and registry observations](verification.json)

Revert just the product commit to restore the earlier bindings. Rebuild the synthetic projection and compare against the 296 control tuples and 61 ordinary test identities. The earlier Android three-install and predecessor API rehearsals, backend image/advisory observations, and database recovery evidence retain their original revisions. This source batch did not rerun that backend or recovery matrix. Signed physical devices, real test-provider flows, representative load and database recovery limits, advisory dispositions and auxiliary-tool qualification still require their respective evidence. [U9 recovery and operations handoff](../../../recovery.md)
