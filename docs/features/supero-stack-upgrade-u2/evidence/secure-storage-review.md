# Independent Android secure storage review

**Verdict: BLOCKED.** The specified flutter_secure_storage 11.2.0 options can delete a previously readable store during first access after an app restart. A passing update on a healthy device would leave this failure case unresolved. Review session `/root/u2_android_entry_review`, issue #7, target `b59b27044bf09ca67694fb4349cd64205cdcba05`. Reviewed only the named revision and exact plugin bytes, independently of uncommitted app changes.

## Findings

1. **Critical — a retry can erase a healthy +121 store and report success.** A normal +121 installation after successful 10.0.0 use has RSA-OAEP/AES-GCM markers, the original default data preferences, key prefix and wrapped-key preferences. 11.2.0 reads those markers through its legacy fallback. With matching algorithms it normally opens the same wrapped key and preserves the store. On first initialization of a new engine, however, an affected Android Keystore initialization exception enters the mismatch handler even when the markers agree. The handler consults `migrateOnAlgorithmChange` with no actual-change requirement (FlutterSecureStorage.java 353–379, 421–429, 1016–1031). The prescribed backup path only makes a backup on an actual change of wrapping algorithm (1381–1396). If the transient error has cleared when the saved cipher opens, a pristine store has no backup records to read (1432, 1451). The routine then deletes the original prefixed entries and wrapped key (1459; MigrationBackup.java 310–349), accepts the empty decrypted result (1471–1473), and signals success (1507–1510). A subsequent read can appear to be an empty installation. `resetOnError=false` only blocks the fallback for a reported error. The deletion here precedes a success callback. This is conditional source-level reachability with unchanged algorithms. Persistent exceptions on both unwraps can instead fail before original deletion. No device failure frequency or observed customer loss is inferred.
2. **High — incomplete backups can look successfully migrated.** For a reachable backup-based migration, an exception decrypting an individual record is logged and skipped (FlutterSecureStorage.java 1554–1576). Cleanup removes originals and backups and can report success with the successfully read subset (1451–1459, 1471–1510). The precise branch differs for biometric configurations. An ordinary healthy +121 store with matching defaults skips migration. No biometric opt-in was found in this app. A flag which avoids the catch-level delete-all fallback does not make these backups transactional.
3. **High — historical stores need a separately verified data path.** Repository predecessor `5d0711467bc013e8e22dfa1fa23cdb44808ad7a3` also says 1.5.9+121 but locks secure storage 9.2.2. Its lock SHA-256 is `da34bcbecef60d09cfb909762c21aae498091bcbff2367dff4195e4bd1a1c87f`. The approved prior source locks 10.0.0. Opening v10 and completing migration can bring old defaults forward. Simply installing a v10-based APK does not establish that its storage was opened successfully. V11 removed the legacy cipher/backend implementations. `checkUpgradeStatus` identifies legacy or unreadable storage and probes at most one current entry in a separate native call before initialization. It can help quarantine historical data, but cannot exclude a subsequent transient exception on the legitimate v10 store. The actual distribution of historical installations is unknown. [Published breaking changes](https://pub.dev/packages/flutter_secure_storage/changelog#1100---2026-08-06)
4. **Prior laboratory fidelity.** The b59b2704 fixture uses the actual pinned old plugins. Its extraction preserves unmodified workout serialization/repository and provider and executes the original login exchange and preference callers plus the two channel paths, with enumerated synthetic account, server, FCM and UI substitutions. The workflow compiled and installed the old lab APK on isolated API 30. Prior seed failed because the release runtime could not resolve the dynamically named drawable `ic_stat_supero`. The historical trial supplies neither a successful cold-start/channel rehearsal nor a candidate update. Source files alone do not establish what survived Android release resource shrinking. [Hosted prior trial](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47649067243/job/146080690757)

## Resolution and limits

The December 6 pub registry lists 11.2.0 as both the latest version and the newest release. The proposed flags plus an app-side status preflight do not provide the fault/restart invariant. Use a published corrected release when available, or obtain independent plan and authorization review for a specific compatibility implementation/configuration change which fails closed on a transient same-cipher open, preserves every recoverable original until durably verified, and handles legacy cohorts. Verify with synthetic native device tests across first access, interruption, process restart and retry before approving the gate. Avoid silent deletion or a pin downgrade. No fault payload or destructive runtime trial was created. This is a native source and published-metadata review. No release approval, account census or proof of a failing physical device is implied. [Published registry record](https://pub.dev/api/packages/flutter_secure_storage)

**Score for the prescribed configuration against the storage gate: 45/100.** Deduct 40 for loss of intact data on an internal retry, 10 for partial migration cleanup, and 5 for missing direct-legacy/retry evidence. A critical finding blocks independently of the score.

## Reviewed raw SHA-256

| Artifact | SHA-256 |
|---|---|
| U2 spec | `a02a4f1b6989ac892d590b88b544dc7c952263cacc19fb905bab2ed033b5a1f9` |
| U2 plan | `f8e086dfa92b6e8447a0cbf199c9a072640ee7632f2051080a3c7133a31f5965` |
| Old application lock at b1f1add7 | `622077722f4bea41a8fe798d371151a636cf3cd69bae355ca0d1c28a72353783` |
| Prior rehearsal lock | `70e4de89c2f755a233d02e2274b334fa1124e00d638757fb351592fe6ac1ecc7` |
| Old 10.0.0 Dart options | `14c0269a12b389bfb2bb275c2d77c293e68c96556b99f7710a57ef50aa7e67c1` |
| Old 10.0.0 native FlutterSecureStorage | `3af63b1c7ab4ef748794861f115d944cd3488375a26b446b104b00015c0080ca` |
| Old 10.0.0 StorageCipherFactory | `eb59e913cb18d7126515292e95c9cccece426a0e6c5f5591d919ff39e034dc0a` |
| Published 11.2.0 archive digest | `d4e1fb6b2cb524868929e78dc0282fa000554b22060fb53789dc481c9fc95bb8` |
| 11.2.0 Dart options | `18bcd09b5444a5f2b8651b4d84995e83148b7521e1616ca6351ed2e1709da86e` |
| 11.2.0 FlutterSecureStorage.java | `fe83c8fe978f0bc4e66a8cfe33d020b484683fe837a3e53fd6945a2cba758ed3` |
| 11.2.0 MigrationBackup.java | `4056700281183d57526c4fe5e0c3c1fa0ebe23bdc56f055b5dec5025de177b0a` |
| 11.2.0 UpgradeInspector.java | `13729271b9541d59b17f56adc564fc7c6d13dbfe4bf4f0280bee3de3bf1f3fe1` |
| 11.2.0 StorageCipherFactory.java | `1b5aa836d15b42886885fbb05b6fac92244ffc11c2df75c41c133aec6baacb65` |
| 11.2.0 NamespacedConfigSource.java | `efee7d10515b89c4818b675a6fc53dc9fc13a2f702f4c6988e6e5a92e33d40e6` |
| 11.2.0 StorageCipherImplementationGCM.java | `d2a7a88658799fa529da57d98d942ce7fe8cc89df69f22e091c2280476f11c38` |
| 11.2.0 KeyCipherImplementationRSAOAEP.java | `2de69a4ea9b7546ccc97ecfa175ce8d71a74e64553e4e2127fe3ac7e49bc6a46` |
| Prior preparation script | `c69506a528eb6871e800582823b3d5733594a9a9fcdfdd23b90d863f2e5b29aa` |
| Prior Dart entry | `580885b2046d40b99ba5b24f75b8ddfc5a97c8cbb4d2157869f7c3256c2117b6` |
| Prior device script | `d7cec0432aa5cc26f7a7f368d54556c3b0b7c3a7a50557e11940bab1b03ba084` |
| Prior synthetic receiver | `251de5ae013d168ff232295d92f4475b35202f9531f3911084e986ff0c350127` |
