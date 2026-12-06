# Independent U2 storage repair re-review

Reviewer session `/root/storage_patch_review` reviewed `f304b154cfacbf4f7b0ca937fba1cccbf41efa70` against the approved U2 specification and plan. The scope includes the locally repaired storage dependency, its source projection and the hosted two-cohort rehearsal. This session used immutable Git blobs, reproducible scratch copies and the actual CI records. No reviewed artifact was edited.

## Resolution of previous findings

- `GenerationMigration` now opens the journal directory with supported public Android constants, checks the descriptor's directory type and syncs it. Cleanup checks `File.delete()` and syncs the directory. The intermediate Java variable collision is gone. The exact six Java classes compiled against the API 24 public Android SDK in this review.
- `SuperoStorage` seals an ordered, length-delimited inventory over the entire live record map and the pointer, excluding the inventory field itself. It updates the inventory in the same preference transaction and verifies it before exposing a committed migrated store. Cold retirement also verifies the preserved historical records against the staged replacement. This addresses silent omission of a whole otherwise decryptable record after migration.
- The journal stages bytes into a separate temporary file. It verifies staged bytes, renames the file, syncs the directory, and verifies the published bytes before creating or selecting a migration generation. It reads the authoritative file directly, avoiding the earlier destructive implicit backup handling on API 24.
- Every entry validates a pending migration against the live source before returning an ordinary snapshot. An unrelated GCM store or a nonempty staged original beside an absent live store fails comparison. The journal parser requires canonical serialization, a documented two-field intent or five-field completed state, matching canonical UUIDs and a string wrapped-key descriptor. Unknown fields, invalid writer IDs, duplicate names and unconsumed serialized bytes fail before cleanup.
- The reviewed source still has one process-wide native lock, a compare-and-commit account generation, and a checked synchronous preference write followed by persisted readback. The candidate graph must exercise the real app routes, including account deletion. The historical `userProfile.dart` directly called `deleteAll()`, which this dispatcher rejects.

## Independent commands and evidence

1. Fetched the official pub.dev archive, verified its SHA-256, compared the complete documented archive projection with exact Git blobs, rebuilt the per-path manifest and delta, and checked the unmodified BSD 3-Clause notice. There were 46 projected upstream files, five local additions and two modifications, for 51 final files. All nine Dart files match upstream. The local package identifies itself as `11.2.0+supero.1`. [Published archive](https://pub.dev/api/archives/flutter_secure_storage-11.2.0.tar.gz)
2. Ran `python3 flutter/tool/verify_storage_source.py` in a reconstructed copy. It accepted all 51 files. In a disposable copy it exited 1 and identified LICENSE after a one-byte addition.
3. Used Temurin javac 17.0.21.1 with Google's official API 24 platform stubs, plus AndroidX annotation-jvm 1.9.1, to compile the exact five repair classes and the upstream configuration class. Repeated the same six-source compile against Google's public 37.0 platform stubs. Each invocation generated six class files and exited 0. SDK and annotation input hashes are below. This checks Java linkage to public Android-floor APIs. Device launch remains a separate gate.
4. Ran reviewer-authored host checks with the exact compiled `AccountGeneration` and the AOSP API 24 `org.json` implementation. All 13 assertions passed. They cover incomplete visibility, legacy classification, active readback and retry idempotence, mismatched pair rejection, generation-2 revocation, removal of both auth keys, preservation of an unrelated value, duplicate revocation, stale activation, and canonical JSON discrimination for correct, duplicate-key and trailing-content inputs. The JSON assertions exercise the AOSP behavior used by the journal's canonical comparison. They do not simulate Android disk or KeyStore. [AOSP API 24 JSON implementation](https://android.googlesource.com/platform/libcore/+/refs/tags/android-7.0.0_r1/json/src/main/java/org/json/)

| Artifact | Raw SHA-256 |
| --- | --- |
| Approved spec | c6ad8f9f88fbd12519a8485b21b0c9c17b4239c177ca0b51381837ba2763e753 |
| Approved plan | 277427593ef0d2d593b1a2a3ff837135639c197eb1d60e68b693f5fbe6312392 |
| Official archive | d4e1fb6b2cb524868929e78dc0282fa000554b22060fb53789dc481c9fc95bb8 |
| Local projection manifest | 109fcaae56f44990033290d3ec6b152a4b6edf391278c8027f4c34882e752acf |
| Seven-file normalized delta | a5f453fd56392ef700dce087739f2ce86d89d8cea32e6287b71a2c9a539ad33f |
| LICENSE | 55dafb084270616f95b9bea53654adda8bdcad95c022a83c4cf8769073f829fa |
| Verifier | 079033408da497e36a28ae0b303c90b1b8392f7d978e798667c3dc94d9e118bf |
| GenerationMigration.java | 91fc974dd7f72fc05b81e3eeaa93e75c5e38ef50ce1a1dd6f960aa934eaa4c08 |
| SuperoStorage.java | 65801d64c9b930112321b3b902253fe038cf1b3790e2998ff861cfc0af27cb13 |
| Rehearsal storage_main.dart | 30426e95ac6fe94ee69a25e743426a3fb9716f2cc5c60b0a93bd247fbd7452a0 |
| Rehearsal storage.pubspec.lock | e22a0ed7117b55e6ee123af722270e695bd082a6150d09fa27490b444694d0ac |
| Rehearsal device.sh | f08a872b4c4d2640671563543515e79100ca99c7668d592f354197256b5a3e64 |
| Rehearsal workflow | 25d59976d86a9b3267f943d8f0ff7de5b017c41760400912c6248101a89a5ec8 |
| API 24 android.jar | 4c438bf1b3d4e6104faccc62e1ffe95ef197b88055497b540a871349e93c8685 |
| API 37.0 android.jar | bf1b4387cc7ca94fc6ef684f040d9d16fbf16248e181819f020736ea2053f177 |
| androidx.annotation-jvm 1.9.1 | 1e343917ebf27ba96fe4dc52b1cad7fd32b738fbc6355bb6cd5b3b305d7212d0 |
| Reviewer host harness | 23e84848a29bc00c37c02b3838034b8162ca8e17f7009f183847d098bc7fd05c |

## Hosted native rehearsal and severity-ordered findings

**Blocker — The upgraded candidate launched but storage import failed on both coherent prior cohorts.** Both jobs built release-mode synthetic APKs, verified package `com.tk_lck.supero`, matched the disposable signer within each pair, installed versionCode 122 over 121 without a data clear, and started the updated process. Before update, the real prior paths passed seeding and cold restart and each read-only probe compared all five expected records. The 10.0.0 prior cohort reported `GCM:5`; the 9.2.2 cohort reported `CBC:5`. Both then reported `U2_LAB_STORAGE_FAILED` with native error code `storage_unavailable` in the candidate import phase. The recorded failure lacks the failing operation and invariant. Neither cohort ever reported `U2_LAB_STORAGE_PASS`. APK and certificate hashes below come from the independently inspected CI logs. The run retained no downloadable Actions artifacts for a second APK digest calculation. [10.0.0 GCM job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47655711068/job/146101511893) [9.2.2 CBC job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47655711068/job/146101511650)

| Prior storage | Prior APK SHA-256 | Candidate APK SHA-256 | Pair signing certificate SHA-256 |
| --- | --- | --- | --- |
| 10.0.0 | 6e188ecdc571964c695d45e001b28df16a7aaf05a993ddf2198afc4d90146ba2 | adfad6cc9033f7bf78d42068cd37e390a4ab0b7f67a63eba67af6813761710f3 | 937afe24daccc51ffd1f2c2b4224001245ff9f226db35bebb92bf1815bdd2df8 |
| 9.2.2 | 6a3d7043c8fc974dc34ca4f7424d7ad37e6214bb80780cc39220f6820fcf2e9d | aaa68848ff7a9443530c810a6dfb4b845e26c437d6e4dbdd6485198df770384a | 9df4ab57c8c5a0dc1248dc71f028b76ef83184bcf6746197bd05dc5c9960e596 |

**High verification gap — Data recovery and revocation remain unproved.** Both jobs exited on import. The candidate's revoke/cold checks did not run. The fixture exercises a synthetic candidate entry point, only checks the channel IDs before upgrade, and does not inject storage failure. Assertions still needed include retained channel settings, app-owned verifier and provider/route behavior, same-signer product updates, controlled process loss and disk failure, shared-engine interactions, untouched bytes on failure, and an API 24 application launch. The observed fixture APK metadata reports compile SDK 36. The approved product compile SDK 37 and full release APK/AAB have a separate gate.

## Verdict

**NEEDS_REVISION, 65/100 for storage adoption evidence.** The previously reported source findings were resolved. The 35-point deduction comprises 20 for failure on both required updates and 15 for unexecuted native negative and application integration contracts. Preserve the exact failing revision and log identities. Capture diagnostics that identify the stage and invariant without emitting stored values, repair the demonstrated defect, and repeat both paired installations. This report advances no PlaySpec validation, full G3, PR or release gate.

