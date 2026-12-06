# U4 hosted native build review

**Hosted native builds PASS. Overall U4 G3/G4 remains BLOCKED (needs_human).** Both jobs completed on the requested revision on 2026-12-06 UTC. Android finished at 21:30:15 and iOS finished at 21:40:31.

**Outstanding blocker.** The release matrix still needs an approved signed iOS test archive, authorized Android/iOS same-signer in-place upgrades with prior test builds, account and workout state after restart, and secure-storage or Keychain retention. Authorized device/sandbox checks also cover provider success and interrupted returns, FCM/APNs delivery and permission states, and the workout, feed/media, timer, sharing, review, ads and email journeys. The operator must supply non-secret references for the signer/provisioning, prior build, supported devices and test accounts. A real device or provider session was outside this review. The two hosted workflows cover the synthetic build and limited Android guest checks below.

**Verification limits.** Neither job runs the default analyzer comparison. Android published build digests in its log. iOS published binary inspection reports and the lock. I independently rehashed the published archives and their reviewed entries. The jobs retained no downloadable APK, AAB, Runner.app or signed archive for this reviewer to rehash. Source, job metadata and the published receipts support a pass for both hosted jobs.

Independent session `/root/u4_plan_validation` reviewed branch `agent/issue-9-supero-u4` at `52656cef94607db3ada629ba80b375451135558d`. The run metadata identifies an attempt 1 push at that commit for both jobs. The Git tree for `flutter/lib` is `6a94a3b5c7fb00bbbcbe8e0732ed95f24d4d0756`. The only change since `1078705f548c0eb36edc934186b015eb5e36ccc2` is `flutter/test/login_success_test.dart`.

| Reviewed input | SHA-256 |
| --- | --- |
| U4 specification | `30d1d787fb599d9c0eb148aa71e0d9a0a973485e4c266717437e3b0689a51273` |
| U4 implementation plan | `cae0db9e638308449b5930f53dc82d2f6d3ac9b5e3085a3b3fb6402505f9bcfb` |
| Android workflow | `7ba0f16fe7a4191f926048dd8444e05022dd15c3bda1c2efbe13e168cfec2cca` |
| iOS workflow | `6208b972c67a9411a662a9ad85f0a299abbc41b2a073d6317e838c955d6f9db8` |
| Dart lock | `b54a0c73d03e1e5dea8918f8f0722db7e87f960b27cfd22cdac663fd224a95ca` |
| CocoaPods lock | `842f407829a09393d907002358368503ff9ba115dabccdc8f517ecf44bd1bc92` |

Both workflows selected the commit, prepared isolated provider configurations and pinned Flutter 3.50.2 at `7ba05ddf9b7af365a5d690bd7c42718d74a17a75`. Both invoked `flutter pub get --enforce-lockfile` and `flutter test --no-pub --reporter expanded`. The Android projection supplies loopback transport, test-only provider and ad settings, callback probes and a disposable signer. The iOS projection supplies synthetic Firebase inputs, provider callback configuration, ad IDs and a loopback endpoint.

## Android

The hosted job passed 57 Flutter tests. With Java 17 it resolved release runtime dependencies, built the release APK and AAB with `--no-pub --build-number 122`, and ran `:app:lintVitalRelease`. The job verified the matching disposable signatures, validated the bundle with bundletool 1.18.3, and inspected the direct and universal APKs. Both verifier invocations confirmed package `com.tk_lck.supero`, min SDK 24, target SDK 36, the receiver and packaged DEX classes. The universal APK identity check also covered version name 1.5.9 and compile SDK 37. [Android run 47702967803, job 146250985657](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47702967803/job/146250985657)

| Runner output | Logged SHA-256 |
| --- | --- |
| Direct APK | `8fde1118821224b4bba9e1d5739d0a32022c6a2706ea308ba5532bd0cb4c933f` |
| AAB, same digest at build and bundle verification | `cdba92ee2455009b442551879d600f58d16f5bd27b2709f1a00a0756973e58a8` |
| AAB-derived universal APK | `9d7e411d4c3a89207db814ab84ce83975df82afd4576a4fa73265d13a0f19c1b` |

The guest script rechecked the direct APK before installation. An isolated API 24 guest reached login in process 2682 on first launch and process 2802 on cold launch. Each recorded four intentional provider rejections, zero native provider calls for those rejected inputs, and a resolved background callback. A separate process 2933 recorded one Kakao button press, one native request, a typed access denial and one cancellation completion. The Android run published zero downloadable artifacts. The review cross-checked its SHA-256 and device observations in the job log.

## iOS

The Xcode 27.2 (27B52) workflow verified iPhoneOS and simulator SDK 27.2 and CocoaPods 1.17.0. It ran deployment-mode Pods from a clean tree and required byte equality among the tracked, resolved and installed locks. The offline suite passed 57 tests. The workflow built and verified the simulator with `flutter build ios --simulator --verbose` and the unsigned device release with `flutter build ios --release --no-codesign --verbose`. [iOS run 47702967797, job 146250985625](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47702967797/job/146250985625)

I downloaded both published ZIPs and compared locally calculated SHA-256 with GitHub metadata. The Pods ZIP also contained the exact tracked lock in the input table. The synthetic input receipt has SHA-256 `abea2a7e41650ccfa6a588b9922cd85fb403a34c80d8fa382ec0ddd749e3e781` and identifies the target commit, three generated files and 15 substitutions across five files. Each product receipt identifies the target commit, both tracked dependency locks, 26 distinct registered plugins, product and App.framework minimum iOS 15.0, and bundle `com.tklck.sdbTrainer`. All listed binaries reported the expected platform, matching architecture/minimum counts and minimum OS at most 15.0. Both receipts record the frozen SDK analyzer-exclusion adjustment for the build projection and zero other input drift.

| Published item | Independently calculated SHA-256 |
| --- | --- |
| ios-pods-lock ZIP, artifact 16010222400 | `e6b08d19f0932df90c0ae0b33871f8e31afce3b4eb1d27d5c8b02a6c3bd46948` |
| ios-native-receipts ZIP, artifact 16009829273 | `a1ff579faadcc81d663fd278ae97e9d23919912a17c6d74b827389aabf01111f` |

| Product | Images | Runner architecture | Receipt SHA-256 | Runner SHA-256 in receipt | App.framework/App SHA-256 in receipt |
| --- | ---: | --- | --- | --- | --- |
| Debug simulator | 44 | x86_64, arm64 | `21837f9739d20d3890043a16ec0ea3474e5a7d8a9bd0976740c521892f7fa13e` | `50ad27f1dc88cc818bf9d21f8fbceb095ae946c7afda598bb495e87800353676` | `d573b1f8ef59f94443bba256165ed05cc8042be56aab9926a8b339f3c837de86` |
| Unsigned Release device build | 42 | arm64 | `c008dbc1dd9f67416e7fe21226b78339622be39c7f8d91d010f41a9eb9f12fea` | `8a9e9dee36341e95982068f44662cfb29e822967b65d9dc64b955fb0362ded37` | `140a8fa853fbf277e3aa8bde7bec338f3dad1e2ddbf293c70d2a6b67f93efb64` |

The companion files in this directory preserve the exact job metadata and step conclusions, allowlisted log observations, downloaded iOS archives, receipt summaries and source hashes. This checkpoint was written in scratch. Branch and PlaySpec gate state were outside the review.
