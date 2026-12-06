# U3 independent native and compile-harness checkpoint

Issue #8, 2026-12-07. Independent Codex reviewer session `/root/u3_native_review` performed the original review and the re-review. The author worked in a separate session. Both reviews used merged U2 `dd2eb13269ec1338ed272758a3819ef19e3a7ba3` as the product baseline. The operator selected iOS 15.0. [Decision](https://github.com/TaikoYamaguchi/sdb_trainer/issues/8#issuecomment-7462218904)

**Original verdict — changes required.** The reviewed revision was `41ed8fa2163b281e9e64eb0e0608f353b7fa0f95`.

**Re-review verdict — two verifier gaps remain.** The native project and fixture corrections address both original deterministic build blockers. The revised contract correctly describes the Kakao provider boundary. The linkage verifier can still accept a file that the dynamic loader cannot locate, and one fixture substitution can conceal a missing configuration field. These are findings about the checks. The available evidence does not establish a defective binary. Partial G3-iOS is pending.

The re-review covered product and harness revision `ce7290236983220e02a58c534957a9fc2c2d5c21` under the revised specification and plan at `1e968e663838a8cdc3ef7d15ca1f9a418636f12a`. Git comparison confirmed identical product, workflow and verifier inputs between those revisions.

## Open findings, by severity

1. **Medium — the dynamic linkage check assumes search paths.** In `evidence/verify_ios.py` lines 122–145, every `@rpath` reference can resolve to either `Runner.app/Frameworks` or the app root. The code never reads an image's `LC_RPATH`. For a loader whose effective path list contains only `@executable_path/Frameworks`, a misplaced app-root dylib passes this test and remains unavailable to dyld. The Runner project at lines 396–399 sets the Frameworks path and also inherits settings, so the built load commands matter. The symbol search also includes every enumerated framework, even an image outside the Runner's load graph, and accepts class-name suffixes. Check required load commands for each Runner slice using the loader's recorded run paths, account for inherited and system paths, and bind registered class definitions to loaded images. Flutter's explicit native-asset manifest provides a separate root for dynamically opened assets. A read-only inspection of both real products can also supply this evidence. [Verifier](verify_ios.py#L122)
2. **Low — the ad application identifier is counted without checking the source field.** In `evidence/prepare_ios.py` lines 71–75, assignment to `info["GADApplicationIdentifier"]` creates the key if it is missing or replaces an invalid value. Line 93 records four plist substitutions in either case. A product revision missing the ad application identifier could consequently produce a valid synthetic plist. Require an existing string matching the expected application-ID format before replacement, record only the check outcome and substitution count, and keep the original identifier out of the receipt. The generated fixtures and the 14 individual ad-unit substitutions are accounted for. [Preparation script](prepare_ios.py#L61)

## Original findings and disposition

| Original severity | Evidence at the original revision | Disposition at re-review |
| --- | --- | --- |
| High | The Xcode resource file reference uses `SOURCE_ROOT` and its build-file ID is in Runner Resources. The fixture created only `ios/Runner/GoogleService-Info.plist`. The referenced `ios/GoogleService-Info.plist` was absent. | Resolved in the source and fixture. Preparation now checks the PBX reference, writes the root fixture and compares the packaged resource to that path. The saved fixture at the reviewed revision contains the root file. Packaging still needs a built product. |
| High | Both LLDB attributes and the Metal setting were absent from Runner's scheme. The frozen SDK's debug and Metal migrators would rewrite a tracked input. | Resolved in source. I parsed both scheme revisions. TestAction and LaunchAction now specify `$(SRCROOT)/Flutter/ephemeral/flutter_lldbinit`, and LaunchAction specifies `enableGPUValidationMode="1"`. These satisfy the pinned LLDB and Metal migrators. |
| High | The original contract guaranteed that a post-disposal callback could not initiate an exchange. The pinned Kakao SDK can exchange a code and persist a provider token before returning to the app. The app can also initiate a fallback or call `me()` before entering its guarded `_social` method. | Resolved for the revised U3 contract. The specification identifies the Supero account exchange, Keychain activation and protected navigation as the guarded operations. It records the provider-side behavior. The plan assigns disposal, provider cleanup and retry to U4. No product authentication code changed. |
| Medium | Scanning for plugin names in raw binary bytes admitted strings from the generated registrant. The verifier also allowed a missing App framework, accepted arbitrary simulator slices and identified the Objective-C native asset by a filename substring. | Partly resolved. The verifier now requires defined Objective-C class symbols per Runner slice, checks image architecture compatibility, requires both Flutter and App frameworks, and maps the exact Objective-C asset ID through the native manifest. The dynamic loader finding above remains. |
| Medium | The baseline omitted the generated Firebase plist, options and loopback endpoint. Individual ad-unit rewrites had no expected paths or counts. | Substantially resolved. The saved fixture manifest identifies three generated and six modified paths. All nine hashes match their files and the drift baseline. Counts for the four Dart files containing ad units are 4, 2, 4 and 4. The plist ad-ID check above remains. |

## Evidence and verification limits

I checked the local Flutter 3.50.2 SDK at `7ba05ddf9b7af365a5d690bd7c42718d74a17a75`. Its iOS build targets package `NativeAssetsManifest.json` inside `App.framework/flutter_assets`. Its Apple native-asset builder records the absolute `@rpath/<framework>/<binary>` mapping, and the frozen `objective_c` hook declares `objective_c.dylib`. A read-only, in-memory two-slice Mach-O fixture confirmed the local Apple `vtool` reports both simulator slices with the expected platform spelling. I parsed both checkpoint Python scripts and compared the committed candidate Pods lock byte for byte against the saved bootstrap lock. Its Podfile checksum matches the committed Podfile. The lock records CocoaPods 1.17.0, Firebase/CoreOnly 12.19.3 and Google-Mobile-Ads-SDK 13.13.0.

The native source establishes a 15.0 floor in the Podfile, framework metadata and all six project/Runner deployment settings. Profile selects its own Pods xcconfig. The same Main storyboard uses FlutterViewController. The app delegate registers plugins once on the implicit engine and installs the notification delegate before launch completes. The frozen Google and Kakao plugins subscribe to scene URL delivery, Apple returns through AuthenticationServices, and the Dart login/session code gates Supero account activation on the current attempt. Notification background mode and the effective-permission check are present in source. The bundle identifier, signing settings, entitlement bytes, storage defaults and restore/clear implementation match merged U2.

This checkpoint covers source, the existing synthetic projection and the candidate lock. I did not independently run CocoaPods deployment replay or either full Xcode compilation. The actual linked products, resolved effective settings and tracked-input stability during those builds require hosted evidence. U4 retains signed archive and device-update verification, Keychain and workout retention after update, real provider cancellation/retry and notification delivery/tap. I made no service calls and used no production provider configuration. The only reviewer-authored file is this report.

## SHA-256 of reviewed inputs

| Artifact | Original | Re-review |
| --- | --- | --- |
| Specification | `69b1a2399fc124cf14ee21b1c0757fd1050341646b02e77a12e0d41cf3f4a6c0` | `963f83b5dce2157522c552ed6c23ddf5279dafae37358c1e9e4187705a2358a2` |
| Plan | `dfa0267d690ff224e99322607f0774a80bead5eec136d02d29517efe2d12ce69` | `0d8e2aa863fe007ed81f860c8009f72c67edd69870fa53c8ea5e077f33930734` |
| Hosted workflow | `1e0c0117880f010b58cd7537a2796c4e215720b97e7b1b30fdfd71970167b7a2` | `c5aa3d822064de60de74148d3b79d978eec8b292b3dae5f883bf155367072562` |
| Preparation script | `dddc8e9c669661fc771edf15fd6452ef1bd658e8e762dc53a21d63fdf0c38f57` | `d2146c15fefd24e2abd3e71600ad1dec84bb650af948ea9d9eb501648c9a48b2` |
| Verification script | `24b3f4c6fe0812035dafda22245f2675b1850bf676445e85c8739599acba12e8` | `cd2889178da7d7c2292af4071745850d7d027962788219766541ac1ea4625440` |
| Runner scheme | `e3f54895b58046666249438ec61f298ba1601470d710751b775e5bc3e339c96a` | `8cf425a5f1dd7d03f39e2391d108fc4b892fef7fa44afabd22f00960cd9e10ea` |
| Pods lock | `a87fd517fe36050949abb67d21daa2a06b8f8d15f5125f389cd5139376e84fe2` | `842f407829a09393d907002358368503ff9ba115dabccdc8f517ecf44bd1bc92` |

Both checkpoints use Dart lock `b54a0c73d03e1e5dea8918f8f0722db7e87f960b27cfd22cdac663fd224a95ca`, entitlement file `194400f31db6abd7c0fa181de74685f7615cdaaba23cbc319258614e820e819e`, Podfile `43a1e80e76fe835c25ce61928a187f6b4ea200171af3a9a19a7003ab7eafde3e`, AppDelegate `2c7e270b0108521f16e9adae8f641429d66391f0a714b3f40bd32ee00975f7b6` and Xcode project `feaf624d9a3883dfbf6067e86e9acf6f713cdb46450c651732006ed26a377c7c`. The revised local synthetic input manifest has SHA-256 `612845108aac54c7ccb8963480ce21bf18c447c0aee10f8f965a504d8c6814bb` and its drift baseline has SHA-256 `194f61d311c2c40807470e45912181b3e9cdecb833ba4e7665226289858fe227`.

## 2026-12-07 follow-up on run paths and the ad-ID fixture

**Verdict — the ad-ID finding is resolved. One medium-severity run-path finding remains.** Independent reviewer session `/root/u3_native_review` inspected `425471fd59fccbb736bdf83fa3d26cf09a7108e0` against the same merged U2 baseline and revised U3 requirements. The previous report at that commit has SHA-256 `e83fbf5f424c58178659dc71c54a86674107155f3070ece77c27ed1923c3fb64`.

1. **Medium — system run-path candidates are accepted without checking the install name.** The new traversal starts from Runner, reads each image's load commands per slice and follows its own and inherited run paths. The unconditional app-root fallback is gone. However, `resolve()` returns the system marker as soon as any candidate's expanded path starts with `/usr/lib/` or `/System/Library/`. Appending a framework name to `/usr/lib/swift` does not establish that Apple supplies that framework. I exercised the checked-in function against the saved Receipt bundle. With `/usr/lib/swift` before the real Frameworks directory it classified the real `Probe.framework/Probe` as system. With the Frameworks directory first and `/usr/lib/swift` second, it classified the absent `ReceiptMissing.framework/ReceiptMissing` as system. The former can produce missing-class errors for a valid app. The latter can conceal a missing required dependency that has no registered class. Verify candidate install names against the platform's SDK library stubs or a bounded, verified set of system install names. Continue searching subsequent run paths when a system-directory candidate has no corresponding library. [Resolver](macho.py#L22)
2. **Original low-severity ad-ID finding — resolved.** Preparation now checks the source field before it substitutes the sample ID or records a receipt. I executed the reviewed condition against the saved missing-key projection, an empty string, an invalid prefix, a non-string and the Google sample. All four negative controls stopped, and the sample passed. A non-string raises a Python type error, which also stops preparation. This check covers local format and presence. [Fixture validation](prepare_ios.py#L74)

The positive arm64 macOS control linked `ReceiptProbe` to `Frameworks/Probe.framework/Probe` through its executable's recorded `@executable_path/Frameworks`. The separate `ReceiptGhost` definition in an unloaded root dylib, the suffix-only class name `Probe`, and an app-root dylib requested through the framework-only search path all failed their checks. I independently read the Objective-C metadata fallback and observed the exact `ReceiptProbe` class. These results resolve the earlier orphan-image, suffix and unconditional root-path cases.

The frozen Objective-C native asset hook links Foundation. The verifier checks the manifest entry and asks the same resolver to locate its image. An actual simulator or device product's load commands, SDK install names and native-asset dependencies were outside this follow-up. This review exercised local inspection code without launching the fixture or calling a service. Full hosted build, replay, G3 and U4 verdicts remain outside its scope.

| SHA-256 input | Digest |
| --- | --- |
| Mach-O helper | `07b88454a88d124dbe329ba9e3651a9555e907f5ad517f3d5952d20d455b3858` |
| Verification script | `7183eab6986fe651a67c61141549312acdab6c2890168340a5797821d21a22f8` |
| Preparation script | `ffd620882b948aefbc8deba78cf6691ec5d2cdd4d49c6ca6689945b26bcaee80` |
| Workflow | `8cdf81692fc6b573641ffa13b809c57ae191807250dbd4ca177a28bd0b5efffe` |
| Control executable | `29f4586baca1d099648826bb76fdd5f58b4a895aac0903bc9c883b228ae86c89` |
| Linked control framework | `83844f04e6ccf29ea8f2e79f4691c6fd47b1e2b793c6ce3607face8703bd7caa` |
| Unloaded control dylib | `4f67969a9c47679fb60a6b8901756f9af3fbd3c0306d5754c29df5e5ec434e65` |
| Missing-key projection's Runner plist | `3dd93ae033ec49d49b156f0d2ee13f53d582f8717c885a1b9242392600b2c2ab` |

I rechecked the specification `963f83b5dce2157522c552ed6c23ddf5279dafae37358c1e9e4187705a2358a2`, plan `0d8e2aa863fe007ed81f860c8009f72c67edd69870fa53c8ea5e077f33930734`, Pods lock `842f407829a09393d907002358368503ff9ba115dabccdc8f517ecf44bd1bc92` and Dart lock `b54a0c73d03e1e5dea8918f8f0722db7e87f960b27cfd22cdac663fd224a95ca`.

## 2026-12-07 final source and harness checkpoint

**Verdict — prior findings resolved for this checkpoint.** Independent reviewer session `/root/u3_native_review` reviewed `86ad8e6ea13eaac38c57f41b29b5216cdfd2f649` against U2 `dd2eb13269ec1338ed272758a3819ef19e3a7ba3` and the revised U3 requirements. No open findings in the requested source and harness changes. The preceding report's SHA-256 is `484347e1c840a90c96a5f301dcf95e2b4ba83ac1cdd90e32efc6f90461c65816`.

- **Previous medium-severity run-path finding — resolved.** The verifier gets the SDK path for the product's named platform and passes it to the graph walk for each Runner architecture. A system-directory candidate must now correspond to an image or text stub under that SDK. I reran both earlier failures with the Apple macOS SDK and the recorded arm64 Receipt control. A leading `/usr/lib/swift` continued to the correct bundled framework. An absent framework followed by a system search directory raised a resolution error. The real SDK's `libSystem.B.dylib` resolved as system, an invented system-library name failed, the unloaded root dylib stayed unreachable and its class was rejected. The positive graph associated the exact control class with its linked framework. The previous ad-ID fix also retains its reviewed bytes. [Run-path resolution](macho.py#L22)
- **App framework deployment minimum — verified against the frozen tools.** The source plist is byte-identical to the Flutter 3.50.2 app template. At SDK revision `7ba05ddf9b7af365a5d690bd7c42718d74a17a75`, the deployment migrator removes the old template key, including a literal 15.0. The iOS bundle target copies the template into the product and writes the SDK's iOS deployment value, 15.0, to the packaged plist. The verifier now requires exactly that value in the packaged App.framework and separately checks each bundled Mach-O's deployment minimum. This supplies the effective framework minimum called for by the plan and avoids a routine source rewrite. [Packaged framework check](verify_ios.py#L138)
- **Analyzer migration — exact exception verified.** The committed analyzer file matches merged U2. I independently compared its bytes with the saved generated file. The full difference adds only the analyzer exclusion list for `build/**` and `ios/**`, consistent with the pinned migrator and the iOS-only projection. I executed the checked-in exception condition with the matching pair and with altered source and result digests. Only the matching pair cleared analyzer drift and supplied the recorded migration. A simultaneous Xcode project drift remained in all three controls. [Drift check](verify_ios.py#L145)

**Limits.** The linkage controls ran on arm64 macOS. System classification establishes that the target SDK contains the named image or stub. It does not independently prove device availability of every symbol or deployment compatibility of every weak import. I inspected the frozen packaging code and its regression test for the literal 15.0. I did not compile or inspect the actual iOS products in this session. Hosted clean Pods replay, both compile receipts, exact product-level review and the U4 device/provider evidence retain their separate gates.

| Reviewed SHA-256 input | Digest |
| --- | --- |
| Mach-O helper | `e17818462efa9273a4e93603afca9f4d295b326f3e6b2982afab2314d78fc795` |
| Verifier | `b528d95ea05cb129291d005bbd806b052a6f8788d29aa506d8d0037285b7d61d` |
| Fixture preparation | `ffd620882b948aefbc8deba78cf6691ec5d2cdd4d49c6ca6689945b26bcaee80` |
| Workflow | `8cdf81692fc6b573641ffa13b809c57ae191807250dbd4ca177a28bd0b5efffe` |
| Source AppFrameworkInfo.plist and pinned template | `da12038f9b2688a8a26160fea2609fa8fcb11421448c109f09c0f573efe7698d` |
| Source analyzer options | `8d5495befc5cfbf19180cf122f6884f8337e2b26371c2445602df41fe547ed62` |
| Generated lab analyzer options | `566e00492c17d5216aabf65c0a3f2f968d141e8ee982742e752cb2a9496db8cb` |

I rechecked specification `963f83b5dce2157522c552ed6c23ddf5279dafae37358c1e9e4187705a2358a2`, plan `0d8e2aa863fe007ed81f860c8009f72c67edd69870fa53c8ea5e077f33930734`, Pods lock `842f407829a09393d907002358368503ff9ba115dabccdc8f517ecf44bd1bc92` and Dart lock `b54a0c73d03e1e5dea8918f8f0722db7e87f960b27cfd22cdac663fd224a95ca`.

## Runtime-loaded dependencies and nested images

Independent reviewer session `/root/u3_native_review` examined the operator's additional native-asset and SDK-stub findings against the same specification and plan. The review used independently compiled host Mach-O controls with both arm64 and x86_64 slices. No iOS product or device behavior was qualified by these controls.

| Source revision | Findings, evidence and verdict |
| --- | --- |
| `1933848939580431f3f436d5a861b4caa9e63140` | Changes required, 3/4. On both architectures the asset walk followed the child and grandchild and rejected either missing library. A class present only in an asset child could no longer satisfy Runner registration. The SDK evidence correctly claimed only named-image or stub presence. One medium-severity finding remained. When the reviewer replaced an x86_64 child with an arm64-only image, otool returned exit 0 and empty load output. The graph accepted the child. Reviewed macho.py SHA-256 `14894b8955c010c4606019786c64c63da439102d320ef27352c51eaad855eb1b`, verify_ios.py `8fe79bb14262361ba9a858ba952c1165ccf43264f8492bebbae55d1f7620e3b7`. |
| `e06de97f3af191dbeb33bf5fd9e102b93a07f70c` | Pass, 4/4 for these four checks. The reviewer exercised the committed graph and packaging checks. Valid nested child and grandchild images passed on both architectures. Missing children or grandchildren, a missing x86_64 slice, empty load commands, a different platform and a 15.5 minimum were rejected. A class found only through the asset stayed ineligible for Runner plugin registration. No remaining findings for the examined changes. Reviewed macho.py SHA-256 `8e4b4dc50f3d71d7f820ee2594a212267d3c6b827a7d74c9ce799617ed1116a1`, verify_ios.py `aabc4ca623bff30265d758d2a13429c71c6a32b85296fb250a451496344c269a`. |

Both reviews checked specification SHA-256 `963f83b5dce2157522c552ed6c23ddf5279dafae37358c1e9e4187705a2358a2` and plan SHA-256 `0d8e2aa863fe007ed81f860c8009f72c67edd69870fa53c8ea5e077f33930734`. The iOS SDK-stub check leaves target architecture declarations and individual API availability untested. [Operator controls](https://github.com/TaikoYamaguchi/sdb_trainer/issues/8#issuecomment-7462941684)
