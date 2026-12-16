# Isolated iOS storage measurement

**Blocked before installation.** [Job 153326172389](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49770030630/job/153326172389) ran once on efd22acc89c63a1583ef9ea5a0f54ac8b7265a80. The [hosted receipt](hosted.json) records the ARM64 runner image, exact source and lock hashes, resource samples and stage timings. The [offline review](local-review.md) covers the earlier publication and qualification check.

| Stage | Observation |
| --- | --- |
| Build | Three CPUs, 7 GiB RAM, 48,455,073,792 free bytes before build. Toolchain, package identity, plugin registration and Pod checks passed. Compilation took 112.54 s. The final ARM64 simulator bundle passed parity checks and both locks stayed unchanged across compilation. |
| Readiness | 45,322,276,864 free bytes before the simulator step. Creation and initial ownership check passed. Boot took 3.72 s and bootstatus returned success in 172.05 s. The subsequent `xcrun simctl list devices --json` reached the 90 s command limit and reported timeout at 97.53 s. The driver could not confirm the same device was Booted. Readiness failed after 274.09 s. |
| Keychain | Zero installs, zero launches and zero storage receipts. Initial absence, seed, cold readback, verifier count, setting preservation, re-entry and logout are all unobserved. |
| Teardown | For the newly created simulator only, ownership was checked again, shutdown returned success in 6.64 s and the inventory confirmed Shutdown. The driver rechecked ownership, deleted the simulator in 0.66 s and confirmed absence. Cleanup passed in 52.35 s. The measurement still failed. |

The inventory timeout has no established cause. Later availability during cleanup does not establish readiness at the failed check. No evidence supports changing the command, dropping the ownership check or increasing deadlines. No retry. A future measurement needs a demonstrably healthy fresh hosted environment and an independently reviewed reason to expect different behavior. [Recovery instructions](../../recovery.md)

Used the [workflow commands](../../../../../.github/workflows/supero-u9-storage.yml), [build driver](fixture/build.py) and [device driver](fixture/device.py). Read exact run and job metadata via `gh api repos/TaikoYamaguchi/sdb_trainer/actions/runs/<run>` and `gh api repos/TaikoYamaguchi/sdb_trainer/actions/jobs/<job>`. Hashed the raw output of `gh api --allow-escape-sequences repos/TaikoYamaguchi/sdb_trainer/actions/jobs/<job>/logs` and retained only selected observations. Compared GitHub refs, compare paths and decoded Git blobs against Git and disk using `gh api` and `git show`.

## What was exercised

[Candidate efd22acc](candidate.json) retains the Flutter tree 95f64d77e0a6db07d791293dcf02fa9706f68ba3 and local storage tree d1675153ead4c821370d9a318e5398af565b75a7. The new [workflow](../../../../../.github/workflows/supero-u9-storage.yml) is limited to pushes on the registered branch affecting the fixture or that workflow. It uses a public fetch at the event SHA, empty permissions, a fresh standard xcode-27 VM and an isolated Pub cache. No app binary or credentials are uploaded.

| Boundary | Compared inputs and limits |
| --- | --- |
| Session logic | Exact account_session.dart, app_storage.dart and [two-launch probe](../clear-dec16/simulator.dart). Same storage options and generated records. The probe seeds the post-interruption shape. It does not force a native crash during a delete. |
| Dart | 45 package identities from the app lock with matching hosted hashes, local storage 11.2.0+supero.1 and Darwin 0.4.3. Flutter 3.50.3 at 493b58a7 and Dart 3.14.3. [Frozen source hashes](fixture/inputs.json) |
| iOS | Target iOS 15 with the app Podfile and Debug and Release xcconfig inputs. Require Xcode 27.2 27B52, simulator SDK 27.2, CocoaPods 1.17.0, Darwin pod 10.0.0 from the same package and checksum 46e401699982ee74142909676535e0f6a7321e58. Pod and Pub versions are independent. |
| Shell | Fresh SDK template and dev.supero.storageprobe bundle. Only the storage plugin is registered. The shell omits the app's APS and Apple sign-in entitlements, provider initialization, unrelated assets, full UI and production identity. No same-signer upgrade or access to the app's Keychain namespace. |

## Verification boundaries

[Commands and exclusions](commands.md) · [Offline receipts](offline.json) · [Candidate reviews](candidate-review.md). The 20 simulated driver cases cover the lifecycle and failure handling. Five substitutions were refused, including changed account logic and wrong plugin registration. The isolated Dart source analyzed cleanly. The app's earlier 194 infos remain open.

[U9 qualification](qualification.json) failed after 76 preconnection refusals and 11 checker tests passed. All 18 local decision lines matched. Strict G1 and G3 fail. Firebase Admin 7.8.0 with HTTPX 0.28.1 remains the engineering combination. Independent overall acceptance, signed archive, physical upgrade cohorts, identity, real OAuth and push, representative recovery with approved objectives, advisory review, operational backout and checklist, matched load and auxiliary usage or approved exclusion remain open.

[Historical control](control.json) · [Prior attempts](../clear-dec16/hosted.md). Two failed installs ended with deletion confirmed. The third failed readiness, shutdown and deletion. Its resource disposal remains unconfirmed. A fresh job cannot close that uncertainty. No U3 rerun, earlier resource action, release, PR, waiver, merge or deployment.
