# Independent review of native Android storage fault evidence

Reviewer session `/root/storage_patch_review`, U2 implementation checkpoint. Exact revision `5095e1f14355586e92552f6f825910528e47ea70`. Normal comparator `9efe98d39ebc16b31a3eebeca1768c0376a52548`. The governing U2 spec SHA-256 is `c6ad8f9f88fbd12519a8485b21b0c9c17b4239c177ca0b51381837ba2763e753` and the plan SHA-256 is `277427593ef0d2d593b1a2a3ff837135639c197eb1d60e68b693f5fbe6312392`.

**Scoped PASS for the measured process interruptions and recoveries. Both CI jobs passed. Full U2 storage failure validation remains pending.** Fresh process inspections observed the old state before a session commit and the expected new state after it. The code and logs also distinguish a successful update of the uninstrumented candidate from the separately compiled, fault-enabled test variant. Each cohort's three builds use the same disposable certificate.

## Findings and remaining conditions

1. **High — One required storage-error path is missing.** The `disk-full` hook throws a synthetic `IOException` before calling `SharedPreferences.Editor.commit()`, after setting the unknown-outcome latch. Only activation exercises it. This tests a native pre-write error, the user-visible failure and cold retention of legacy state. It does not exercise logout disk failure, real ENOSPC, a false framework commit, a failed fsync, or an ambiguous on-disk outcome. The approved spec specifically requires login and logout disk failure. Add a measured logout-error case that verifies its last complete cold state, retry and acknowledged final revocation.
2. **High — Other preservation and isolation contracts remain open.** There is no corruption/unreadable-record or incomplete-backup case, no simultaneous call from independent Flutter engines, no genuinely fresh candidate store, and no proof of unchanged underlying ciphertext, key identities or zero destructive operations during failed opens. CBC halts before initial staging, immediately before and after pointer commit, and before journal deletion. It does not interrupt temporary journal publication, the initial Keystore allocation, actual filesystem mutation, or the interval between journal deletion and directory sync. The lab entry point cannot establish product navigation closure, provider clearing, channel settings after update or an API 24 application launch.
3. **Medium — Some assertions permit a weaker test to pass.** Instrumented cold checks assert the state string and visible account pair, and use the returned generation as input. They do not assert an exact numeric generation at each recovery. The uninstrumented candidate separately asserts 0→1→2. The `disk-full` case accepts any `storage_unavailable` and the durable job output prints its Dart PASS marker, not the native hook-hit marker for that particular case. The driver accepts prior marker text without checking the current PID, and some `logcat` dumps visibly repeat previous PIDs. This reviewer deduplicated the raw entries and confirmed distinct appropriate PIDs for every scheduled interruption and inspection. Future runs should bind markers to the present scenario and process, assert the specific injected failure, and compare numerical generations.
4. **Low — The process mechanism has bounded evidence.** The image ran the nine-site instrumenter and the reached non-I/O hooks log then call `Runtime.halt(75)`. The next phase force-stops the application and starts it again. The logs establish hook entry and distinct subsequent PIDs. They do not separately assert the OS-reported exit status 75 or prove which primitive completed process termination. The post-commit hook executes after the physical map verification in `commit` and before the final logical authority readback and Dart callback. Pre-account and pre-token hooks interrupt construction of the in-memory account map, including the point between email and token preparation.

## Exact instrumentation

I reconstructed every normal source file from immutable Git objects and compared the 51 manifest digests at 5095e1f1 and 9efe98d3. All matched. I executed the exact `prepare_faults.py` against this scratch projection, matched both hosted inventory digests, and verified that generating the variant did not change the reconstructed normal files. The fault package has 52 files. It changes the package version to `11.2.0+supero.1.lab`, modifies three Java classes and adds `LabFault.java`. The candidate fixture separately selects the new path/lock and the fault-only Dart entry point. Recompiling the seven relevant generated Java source files with Temurin 17.0.21.1 against public API 24 and 37.0 stubs returned zero for both, emitting eight class files. The normal package has no fault dispatcher.

| Material | Raw SHA-256 |
| --- | --- |
| Normal 51-file manifest | 685aed139eb2260e49c2e5c36a7e0820bb4fa360b14526f87bde7104b92975cd |
| Generated 52-file inventory | d1459043103d6989aa1f06b3f1eecff3b3033532b6251aa1e7913aabe94bf1b3 |
| prepare_faults.py | 18bfbb2aa006aac5d5b1854e840644c6b08e5db2667e2b8c4519c9fc45acfdb6 |
| fault_main.dart and generated lab entry point | 026bb1aa3538d027a302f9dce713e3c09d6fbafa6d8754d0c66ca9c8871b724a |
| Generated fault app pubspec.lock | 771c4dd58da7f129c57d34437aacea4877b09bd2facd202797779e6e316637ff |
| Generated fault package pubspec.yaml | 19a4b57bcd84c156c86d1673651d2ca2086f067d6cfe62e4d3a607588af84db5 |
| Generated AccountGeneration.java | bd3573c934dd5df312071628a48179f98c174d2cd8f4d386500dd2d05b13a874 |
| Generated GenerationMigration.java | 1842f1200096ec3e7b6c6b0e10c13836f7c9300248bdd63777f8d023bfce6193 |
| Generated SuperoStorage.java | 519f242ae14e6dc7de6491805bc9c1da43102db35aba1fc9036d39832be22b49 |
| Generated LabFault.java | c52390288539e2ffd33ebc1c04f5c0cec8498f2c9fb2b217c598766de7347675 |
| API 30 driver device.sh | b56f2efb06fe33b1741f438f5dd8800491a337dc4527471f907c80b7d564f7bd |
| Hosted workflow | 6eb9efae0aad3d290e474e19b23f90909fbae6f435e3d34adf1ddcb4e1b0f267 |

## Measured stages

Both API 30 guests were operated inside a loopback-only network namespace using synthetic data. Each guest first tested the same-signer unmodified storage candidate, versionCode 122 over prior 121. The fresh PID triples for import, revoke and final cold checks were 2480/2546/2604 for CBC and 2454/2509/2568 for GCM. The runner uninstalled only between this entire sequence and a newly seeded prior→fault-variant sequence. It then installed build 123 over the newly populated 121, preserving the data between that prior and its fault-enabled update.

The table records actual distinct Android PIDs from the fault sequence. In a pair, the first PID reached the hook or pre-write error, and the second performed the later cold inspection. The first four CBC-only hooks form a chained migration retry. The next cold call resumes the previous state before reaching the next boundary. The before-cleanup hook runs during open, before returning the requested snapshot. Earlier normal-core readback already independently checked historical encryption on the prior app.

| Scenario | CBC 9.2.2 PIDs | GCM 10.0.0 PIDs | Observed result |
| --- | --- | --- | --- |
| Migration before staging, before pointer, after pointer, before cleanup | 2859, 2908, 2962, 3012 | Inapplicable to the in-place GCM representation | Four distinct reached boundaries, followed by usable legacy authority and retained sentinels |
| Activate before account map | 3062 → 3114 | 2826 → 2877 | Legacy after restart |
| Activate between email and token map preparation | 3170 → 3219 | 2932 → 2981 | Legacy after restart |
| Activate before session commit | 3274 → 3322 | 3037 → 3086 | Legacy after restart |
| Activation pre-write I/O error | 3377 → 3442 | 3141 → 3192 | Failure surfaced, legacy after restart |
| Activate after durable commit, before callback | 3498 → 3550 | 3246 → 3297 | Active and exact expected pair visible |
| Revoke before account map | 3606 → 3653 | 3360 → 3408 | Active with original pair after restart |
| Revoke before session commit | 3708 → 3756 | 3469 → 3517 | Active with original pair after restart |
| Revoke after durable commit, before callback | 3819 → 3867 | 3572 → 3622 | Revoked after restart, both account fields absent from public reads |

The instrumented app checked persisted theme, font and serialized workout sentinel before its operations and during cold inspections. No observed call exposed a mixed active account. These observations specifically address the measured normal-input process and account interruption paths.

## Binary identity and raw evidence

| Prior source | Prior APK 121 | Normal APK 122 | Fault APK 123 | Shared certificate SHA-256 |
| --- | --- | --- | --- | --- |
| 9.2.2 CBC | 0e7e18de792ddb430767214c5fb0eb378338a853a0a966ebfb20d37e182e929a | d178772cef82bfc7d3fa11ed2f6e073ffac4a01c8989048e429299de3f0eb6e7 | 1bf0816fc33e60eeee156f144e8d7bc63e04f77980f4d0704f3444e4aae4ebad | c5bc9e1a795e8040dd6cca3d5d2dc3fb45feff85b8aa353b87b936aec2bcd27b |
| 10.0.0 GCM | 11f307d719ecd79be6dae7d614023ff06c9ecef4654151b8cabe1f92e646581c | 5bab2efe72d5ea5d1349953a2b2ea04165df36bc5946d32a9b8b768feda7b0b9 | 7e4ce9da9f945d6be7278a9b3396ae63c5062a82d51893e2f389d458ef3a4525 | 392f4c5c040cccac3240f0f44a693e6bfb32b74429d289e4456a76f02d25b1a0 |

The jobs report all binary SHA-256 values and signer equality. No downloadable Actions artifact was retained for a second binary rehash. Raw GitHub per-job logs retrieved through the API, including timestamps and ANSI bytes, had SHA-256 `d3ea443e671c2ada7b022dcdc07c0b560b451e1ecd86c4a80ba4ac806886b044` for CBC and `76bc8e3ac3e13fa880bb820da832e2111806918cf056c16d9d5e6138f9222f7e` for GCM. [CBC job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47657927133/job/146108570300) [GCM job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47657927133/job/146108570695)

**Score for failure/retry evidence against the approved plan — 85/100.** Deductions are 5 for missing logout and lower-level disk/readback failures, 4 for untested corrupt and partially published stores, 3 for outstanding contention/raw-preservation proof, and 3 for incomplete scenario, PID and numerical generation assertions. Product UI, API 24 launch, whole-release builds and final phase approval require their own evidence. The reviewed repository was unchanged by this session.
