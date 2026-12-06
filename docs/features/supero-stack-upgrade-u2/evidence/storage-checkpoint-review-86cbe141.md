# Independent U2 Android storage implementation checkpoint

Reviewer session `/root/storage_patch_review`. The author requested read-only examination of commit `86cbe14182725305fadbf4c3630021e1da549d35`. The gate is product dependency adoption against the already approved U2 specification and plan. Review used immutable Git blobs, controlled scratch copies, upstream sources and GitHub Actions job logs. The reviewer did not modify the revision or advance PlaySpec.

## Findings

1. **Blocker — Android release compilation fails.** Job 146097024404 reached the local plugin's release javac task. `GenerationMigration.java` line 54 references `OsConstants.O_DIRECTORY`, absent from the public Android SDK. Use supported descriptor opening and verify directory type before syncing. The emulator installation step was skipped. [Compiler evidence](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47654274470/job/146097024404)
2. **High — Cold migration cleanup can remove the last copy of an omitted record.** At `GenerationMigration.java` lines 163–191, cold cleanup decrypts the staged replacement, validates the live session and deletes the journal. It never checks the complete live inventory against the proven generation. Losing a complete unrelated entry leaves each remaining ciphertext independently decryptable and the session structurally valid. The journal contains the encrypted original that could recover the omission. Verify the persisted complete generation and track legitimate subsequent writes before retirement. Exercise omission, legitimate edit and cold verification independently.
3. **High — An interrupted first journal creation cannot converge on API 24.** Lines 41–75 and 126–138 assume an unpublished first write uses an isolated `.new`. API 24 `AtomicFile.startWrite()` instead opens the primary file when no previous base exists. A process loss before a complete first JSON document leaves a base that fails every later `pendingAlias()` parse, even though the old store is intact and no new alias has been allocated. In addition, `AtomicFile.readFully()` calls `openRead()`, which may delete a candidate or promote a backup before its contents have been validated. This conflicts with preservation on a failed open. Use an explicitly durable, version-independent journal publication protocol and read-only candidate inspection. Exercise failure before first publication and while a backup exists. [API 24 AtomicFile](https://android.googlesource.com/platform/frameworks/base/+/refs/tags/android-7.0.0_r1/core/java/android/util/AtomicFile.java) [API 30 AtomicFile](https://android.googlesource.com/platform/frameworks/base/+/refs/tags/android-11.0.0_r1/core/java/android/util/AtomicFile.java)
4. **High — A journal inconsistent with the live store can be treated as normal storage.** `SuperoStorage.java` lines 75–105 inspect the journal's ID but do not ensure its original and stage correspond to the live generation before exposing a snapshot. A nonempty staged original adjacent to missing live files can return an empty snapshot. A foreign staged original beside a readable 10.0.0 GCM store can be accepted by the early GCM writable path. Classify and validate the full journal against live state on every entry. An incomplete but resumable stage must retain a verified source. Conflicting evidence must yield a closed, retryable state with no mutation.
5. **High evidence gap — The paired candidate reached no device on attempt 1.** The 9.2.2 job stopped preparing the prior fixture when Maven Central returned HTTP 429 for javawriter/ASM. The 10.0.0 prior fixture compiled, but the paired candidate hit finding 1. Its prior APK SHA-256 was `1bfb2e3b27be80a2cec342f7f4a43d534e7827d5a6e1be12152903d6b66caf28`, prior lock `70e4de89c2f755a233d02e2274b334fa1124e00d638757fb351592fe6ac1ecc7`, prior input manifest `c76bddd750ab5f297dba3f82d8cea47f32b5209a6c6715ba91bacb08cd0b11fa`, disposable prior signing certificate SHA-256 `2513600509e138e9317bc165d60116e23ce43ad26cfd6022831d1d34d8fac7af`. No candidate certificate comparison or app update followed. [9.2.2 job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47654274470/job/146097024650) [10.0.0 job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47654274470/job/146097024404)

## Positive checks

Independently downloaded and hashed the published 11.2.0 archive, selected its exact documented projection and compared every projected byte against the immutable commit. All 46 projected upstream files were accounted for. Five Java files were added and two files changed, giving 51 local files. All nine Dart files and the original BSD notice are byte-identical. The dependency identifies itself as `11.2.0+supero.1`. The independently recomputed normalized seven-file delta SHA-256 is `64f213532fac839bd11b8ec584b53be5fad6521fb62975a2be665be2d3bd7c95`. The exact verifier passed on the reconstructed source inventory and rejected one changed byte in a disposable copy of LICENSE. [Published archive](https://pub.dev/api/archives/flutter_secure_storage-11.2.0.tar.gz)

Static inspection found native, synchronized process-owner checking, a versioned account record tied to the email/token pair, generation-based stale-operation checks, one synchronous editor commit for account changes, fsync and comparison against re-read persisted data, and complete staged-map comparison before initial cutover. These design elements have source evidence. Device execution of their interactions remains unverified.

## Exact SHA-256 inputs

| Artifact | Raw SHA-256 |
| --- | --- |
| Approved spec | c6ad8f9f88fbd12519a8485b21b0c9c17b4239c177ca0b51381837ba2763e753 |
| Approved plan | 277427593ef0d2d593b1a2a3ff837135639c197eb1d60e68b693f5fbe6312392 |
| Official 11.2.0 archive | d4e1fb6b2cb524868929e78dc0282fa000554b22060fb53789dc481c9fc95bb8 |
| Projected source manifest | 981478e3e4823dbcf0cfcd9048090b7b89d59b86387fecdfbafc9f2b3a5f1b2f |
| Source verifier | 079033408da497e36a28ae0b303c90b1b8392f7d978e798667c3dc94d9e118bf |
| Original and local LICENSE | 55dafb084270616f95b9bea53654adda8bdcad95c022a83c4cf8769073f829fa |
| Candidate storage_main.dart | 30426e95ac6fe94ee69a25e743426a3fb9716f2cc5c60b0a93bd247fbd7452a0 |
| Storage rehearsal lock | e22a0ed7117b55e6ee123af722270e695bd082a6150d09fa27490b444694d0ac |
| Rehearsal device.sh | f08a872b4c4d2640671563543515e79100ca99c7668d592f354197256b5a3e64 |
| Hosted workflow | 25d59976d86a9b3267f943d8f0ff7de5b017c41760400912c6248101a89a5ec8 |
| AOSP API 24 AtomicFile.java | 4c4e4acbbf47e7817c26dd43ef2ba762eeceeeb7179016382957e12226f07e72 |
| AOSP API 30 AtomicFile.java | 9df7e76954767cf0f23b86790368ec94baa2ea48663276d568fb788aa3022251 |

## Verdict and limits

**NEEDS_REVISION for product adoption, 45/100.** Deductions are 15 for release compilation, 10 for incomplete cold retirement verification, 10 for nondurable first-intent recovery on API 24, 10 for mixed-state classification, and 10 for outstanding native proof. This checkpoint does not grant any PlaySpec, release or PR approval.

The reviewer inspected the exact test source. It calls the plugin from a synthetic candidate entry point and asserts a known prior pair, theme, font, workout list, activation, revocation and stale rejection. It does not exercise the real candidate app’s restore/verifier, navigation/provider clear, engine concurrency, controlled process loss, storage faults, API 24 launch, or channel settings after upgrade. No APK/AAB of the product, connected provider, credentials or production data was exercised in this review. The worktree and reviewed files were unchanged by the reviewer.

