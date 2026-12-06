# Independent native storage re-review

Reviewer session `/root/storage_patch_review` examined the immutable U2 candidate `9efe98d39ebc16b31a3eebeca1768c0376a52548`. Its authority is the reviewed U2 spec SHA-256 `c6ad8f9f88fbd12519a8485b21b0c9c17b4239c177ca0b51381837ba2763e753` and plan `277427593ef0d2d593b1a2a3ff837135639c197eb1d60e68b693f5fbe6312392`. Earlier independent reports at f304b154 and cbf3006c preserve the unsuccessful runs and the reason the clear-text session tests alone could not establish durable Android success.

## Source verification

- The upstream 11.2.0 archive SHA-256 is `d4e1fb6b2cb524868929e78dc0282fa000554b22060fb53789dc481c9fc95bb8`. The 46-file official projection and seven local deltas account for all 51 files in `11.2.0+supero.1`. All nine Dart source files and the BSD 3-Clause notice match upstream. The source verifier passed on reconstructed Git bytes and failed after a one-byte modification to the scratch LICENSE. [Official archive](https://pub.dev/api/archives/flutter_secure_storage-11.2.0.tar.gz)
- The changed `PriorStorage.seal` applies `Base64.NO_WRAP` to newly generated ciphertext. Existing ciphertext, keys and old decoding behavior are preserved. The expanded commit diagnostics still require exact stored values after synchronous commit and fsync. All 81 invariant invocations have string literals for their messages. The only construction of the categorized exception is through the checked helper. There is no value, path, alias or credential in those labels.
- The preceding source findings on journal publication, exact schema and canonical bytes, complete live-record inventory and retention of the encrypted original were addressed in the reviewed ancestry. This session rechecked the current relevant class hashes. Android process ownership, synchronization, account generation and stale-completion checks remain in the single native dispatcher.

| Exact source or evidence artifact | SHA-256 |
| --- | --- |
| Vendored manifest | 685aed139eb2260e49c2e5c36a7e0820bb4fa360b14526f87bde7104b92975cd |
| Normalized seven-file patch manifest | ee6676e92fb5ec41499e278914d6ad89933c8a7586b88f011a0a314b02d0a5e1 |
| Source verifier | 079033408da497e36a28ae0b303c90b1b8392f7d978e798667c3dc94d9e118bf |
| GenerationMigration.java | 91fc974dd7f72fc05b81e3eeaa93e75c5e38ef50ce1a1dd6f960aa934eaa4c08 |
| PriorStorage.java | 9a4686a52ae7a9537fc0dce849f54301468d415dab7a078e2b1ed855cb80e4f1 |
| SuperoStorage.java | 0d1ce2e6c8280c8f577f1a8b12325b16fd303efddf7b1fe50181485a0da4ef8d |
| FlutterSecureStoragePlugin.java | 6e3c59722b8d519799c70d9358b63930188709e146aed30dde574b11553ffc0c |
| Rehearsal storage_main.dart | 90e85d29abe6b0261138c7f83c8ec75c015396e35d13d9a028be799cacc28132 |
| Rehearsal pubspec lock | e22a0ed7117b55e6ee123af722270e695bd082a6150d09fa27490b444694d0ac |
| Rehearsal device.sh | f08a872b4c4d2640671563543515e79100ca99c7668d592f354197256b5a3e64 |
| Rehearsal workflow | 25d59976d86a9b3267f943d8f0ff7de5b017c41760400912c6248101a89a5ec8 |
| API 24 public SDK android.jar | 4c438bf1b3d4e6104faccc62e1ffe95ef197b88055497b540a871349e93c8685 |
| API 37.0 public SDK android.jar | bf1b4387cc7ca94fc6ef684f040d9d16fbf16248e181819f020736ea2053f177 |
| Exact seal/decrypt regression harness | 503885e15386f0da02ffb78833da1c8830889a8da5b774cd83559b3b6fbb713a |
| AOSP API 30 FastXmlSerializer.java | 59e3643b84141ecbae0cd66cef8c847167146a9b7b6fd3f9bcaa3c43abd5ca52 |
| AOSP API 30 Base64.java | bd7b1e83953dda51fda1b96b5211cf43e375105db8f7f5a6dd678efb57fb3364 |

## Independent host tests

1. Compiled the exact six relevant Java sources with Temurin javac 17.0.21.1 against both public Android SDK 24 and public SDK 37.0. Both invocations exited zero and emitted seven class files, including the nested exception. Ran the unchanged 13-assertion account generation/AOSP JSON checks with the revised classes. All passed.
2. Built the unmodified API 30 AOSP Base64 and FastXmlSerializer classes, with an inert standalone compile-time marker annotation, and used the documented indentation settings from SharedPreferencesImpl/XmlUtils. Using the actual compiled `PriorStorage.seal` and `decrypt` and a synthetic AES key, cbf3006c sealed 73 characters and read 77 from the serialized XML. Current 9efe98d3 sealed 72 and read exactly 72. Both decoders recovered the original synthetic value from a historically wrapped envelope. This test isolates the serialization defect independently of the emulator, filesystem and Android Keystore. [AOSP serializer](https://android.googlesource.com/platform/frameworks/base/+/refs/tags/android-11.0.0_r1/core/java/com/android/internal/util/FastXmlSerializer.java)

## Device results

The two jobs of hosted run 47657523713 finished successfully at the exact reviewed commit. For each cohort, the workflow compiled the prior and candidate release-mode test APKs, verified the package `com.tk_lck.supero`, version codes 121 then 122 and matching disposable signer certificates. The isolated API 30 guest passed prior seed and cold restart, installed the candidate over existing data and launched each of three candidate phases in a fresh process. The candidate preserved the five pre-upgrade values at import, hid the unverified compatibility token, activated generation 1, reopened it, committed revoked generation 2, rejected a delayed activation call and remained revoked with both auth keys absent after a further restart. The theme, font and serialized workout sentinel were checked in each candidate phase. The logs identify all three successful phases and their PIDs. The actual pre-upgrade files and caller behavior were represented by the respective validated prior app fixtures. The candidate entry point is the isolated native-storage rehearsal. [10.0.0 GCM job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47657523713/job/146107276011) [9.2.2 CBC job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47657523713/job/146107275906)

| Prior storage | Prior APK SHA-256 | Candidate APK SHA-256 | Pair signing certificate SHA-256 | Candidate import, revoke, cold PIDs |
| --- | --- | --- | --- | --- |
| 10.0.0 GCM | 1fb81972bb1af266d792d9181a9a3a531c211e4969b1d90c09b307afe044f71c | e0102760288beb229f6f2c42c01eece96dcf7b66286f869eea139bd8e6c76a93 | a8b09b61aaf4dcdebcf0875bbe079b6e2158e48e556dc72eee92714f008da92a | 2463, 2522, 2583 |
| 9.2.2 CBC | 04ab8fb5217e2789b0e09a2457eeb38853f8d6fc550aa54c5346c0a00a6863bd | 65fcb6432c5640016ed63f4b42ff9d50d2905678f4570020e5b8d03dc8f6b243 | a5351ce52bcea4b04f917f0ca115b51fe03b2b850cb4e2633c314ee8d33da740 | 2444, 2505, 2562 |

## Findings, verdict and limits

- **High remaining evidence requirement.** The two positive updates support normal operation through the isolated adapter. Native injection of interruptions at the planned key-preparation, cutover and callback boundaries, storage failure, mixed inputs and cross-engine contention still require fresh-process outcomes and preservation checks. Starting a new process after a successful phase provides a different observation from interruption during a commit.
- **High remaining integration requirement.** This run does not exercise the candidate app's real restore verifier, provider/navigation state or account-deletion exit, post-update channel settings and timer cancellation, or an API 24 launch. The stale-call assertion checks the native error code followed by preserved cold revocation. It does not identify that stale call's exact invariant. Product release APK/AAB and full application tests have separate evidence owners within U2. The rehearsal's signer and APK hashes are recorded from the CI output. The job retained no downloadable Actions artifacts for a second binary digest computation.
- **No unresolved source finding for the reviewed normal update path.** The failure recorded at f304b154 and diagnosed at cbf3006c was corrected in the exact source and independently observed on both coherent prior lineages. No production provider, credentials or store-signing lineage were used.

**Scoped verdict — PASS for the native dependency source review and both API 30 normal same-signer adapter rehearsals. U2 storage validation remains pending.** The present evidence scores 80/100 against the full U2 storage contract, with 12 points reserved for native interruption/failure/concurrency proof and 8 for actual application integration. The scoped pass permits the remaining product and fault testing to continue. This report grants no overall PlaySpec, PR, merge or release approval and makes no change to reviewed repository artifacts.

