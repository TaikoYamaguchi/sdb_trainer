# Independent focused-test and iOS product review

Reviewer session `/root/u3_product_review` reviewed `09f5983a43a4390f61d2a101bf5f6269a000d301` against merged U2 `dd2eb13269ec1338ed272758a3819ef19e3a7ba3`. The product, harness and workflow match hosted source `e06de97f3af191dbeb33bf5fd9e102b93a07f70c`. The change from `597a6b5a` only added the fresh local test result.

**PASS for phase 8 and partial G3-iOS.** No severity findings or deductions. All five criteria received 20/20.

| Criterion | Evidence examined by the reviewer |
| --- | --- |
| Source, toolchain and installation impact | Confirmed the approved inputs, Flutter/Dart freeze, iOS 15 decision and iPhone/iPad targeting. Independently fetched the selected public podspecs for 25 roots and 44 external declarations. Their maximum declared minimum was 15.0. |
| Clean CocoaPods resolution | Downloaded the bootstrap and final lock archives. Both contained the exact tracked lock. The fresh deployment install selected 52 Pods from 27 dependencies and passed the lock comparisons. |
| Both products and native linkage | Downloaded the archived receipts and bound them to the committed files. Independently walked all edges per Runner architecture. 41 images were reachable from each simulator Runner and 40 from the release Runner. All 26 registered plugin classes had reachable definitions. All 44 simulator and 42 device images recorded minimum 15.0. The asset graph contained one packaged Objective-C image with four system references per slice. |
| Focused tests and verifier behavior | Verified 43/43 passing in the hosted and fresh local logs. The suite exercises the login UI, disposal, restore/clear and notification routes with adapters. The revised verifier checks asset-only dependencies, slices, nonempty load commands, nested platforms and deployment minima. |
| Handoff and evidence | Traced the scene and plugin handlers, guarded Supero account path, provider-token timing and existing storage identity. Confirmed the U4 and U9 limits. The raw hosted log, archive and committed receipts matched. |

The reviewer inspected the hosted verification outputs. The artifact did not include app bundles for a second local binary inspection. SDK image or stub presence leaves stub architecture declarations and device API availability untested. Signed archive and provisioning, same-signer update, real Keychain/workout retention and logout/restart, OAuth return/cancel/stale callbacks/retry/provider cleanup, and real notification delivery and taps remain blocked in U4. U9 owns integrated G3/G4. [Final compiled products and receipts](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47689819246/job/146209483296)

| Reviewed raw file | SHA-256 |
| --- | --- |
| Specification | `963f83b5dce2157522c552ed6c23ddf5279dafae37358c1e9e4187705a2358a2` |
| Plan | `0d8e2aa863fe007ed81f860c8009f72c67edd69870fa53c8ea5e077f33930734` |
| Result | `00c4b9f85659045f7876fc6debee7253b7f8f8471ce08198280dfc7365a924e6` |
| Product verifier / Mach-O helper | `aabc4ca623bff30265d758d2a13429c71c6a32b85296fb250a451496344c269a` / `8e4b4dc50f3d71d7f820ee2594a212267d3c6b827a7d74c9ce799617ed1116a1` |
| Pub / Pods locks | `b54a0c73d03e1e5dea8918f8f0722db7e87f960b27cfd22cdac663fd224a95ca` / `842f407829a09393d907002358368503ff9ba115dabccdc8f517ecf44bd1bc92` |
| Hosted receipt archive | `4a70eb61a7feffc0a298e4e4397c233210b0dfc271e918eed9cffb831579129b` |
| Simulator / unsigned release receipts | `7f54b6678a2f56a8d3f5b6bdc4b5ce5d6da96548761f4fc22bba7bc60d01fc21` / `48ac9c96ae7ae7ad900cf61948ce0389a3e3ea6f9017156c8c13f9f8289985d4` |
| Synthetic substitutions | `a534200a45b7d17b2306ce7d99fa171ed1a2a9ad003ea65a583fd00064f5b562` |
| Hosted log / fresh local test log | `17c290c1ec098db88b0ddd6f60684d3e7f1ccddd44d440f0e8ed3a4d887d5147` / `82e70161b7796872324db82016daef421b8bd96547b63a0211601de668d429ef` |

## Safe-refactor gate

Session `/root/u3_refactor_review` independently reviewed `e2d28c81a85fafa6c0c823e54f04649de7305e67` against `dd2eb13269ec1338ed272758a3819ef19e3a7ba3`. Verdict **PASS, 100/100** with zero findings or deductions. The reviewer compared all changed paths. The Flutter and local storage product trees, workflows and three inspection scripts match the qualifying hosted source. They checked the callback, guarded state and logout paths, Podfile syntax and the branch diff. They downloaded the GitHub archives and recomputed registration and asset reachability on all three slices. No additional safe local refactor was warranted. The device, signing, provider and integrated gates above remain open. The reviewer did not rerun the hosted compiler or reopen the app binaries.

Reviewed result SHA-256 `07cd0d5fcb99b104de4c243a077ea1992e16d8304477f2935c93be9fe3ee218f`, prior product-review report SHA-256 `8035f0fbf0f52e4b2043f8a11a62e3f6c52f9ad0db4c694919831c45029c389a`, workflow SHA-256 `8cdf81692fc6b573641ffa13b809c57ae191807250dbd4ca177a28bd0b5efffe` and lab preparation SHA-256 `ffd620882b948aefbc8deba78cf6691ec5d2cdd4d49c6ca6689945b26bcaee80`. Spec, plan, verifier, Mach-O helper, lock and hosted receipt hashes match the table above.

## Prepublication PR review

Session `/root/u3_pr_review` reviewed `c7a252f8a334b513ac165ab3c2a177c930c1188c` against remote master `dd2eb13269ec1338ed272758a3819ef19e3a7ba3`. Verdict **PASS for Draft PR publication, 100/100**. There were no severity findings or deductions. The reviewer assigned 20/20 to each of change scope, native builds and tests, product receipts, callback/data claims and Draft PR handoff. They checked the 24 changed paths, downloaded the hosted receipt and lock archives, checked their raw contents, recomputed binary reachability and traced the frozen Dart and native paths. Device/provider, independent binary reinspection and integrated-gate limitations still apply. The raw PR body SHA-256 was `ff6bfc7049a4a493d0e06fc5fdf200e0a98dbce1cdce3584fa337ff248d23a11`, result `07cd0d5fcb99b104de4c243a077ea1992e16d8304477f2935c93be9fe3ee218f` and reviewed report `0910ce12238acf043827e335d9056be370e9925e9c55f4f73ffd848c15662586`. The hashes for the specification, plan, underlying job log, receipts, test log and locks are recorded above.
