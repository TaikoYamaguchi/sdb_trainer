# Android cache recovery and failed attempts

The [implementation plan](plan.md) requires an offline Android replacement and recovery test. The [workflow](../../../../../.github/workflows/supero-u9-cache.yml) uses the U2 allowlisted application projection and the same route-less guest boot. Only these test APKs use [the cache entry point](cache_probe.dart). The normal release builds and their API 24 cancellation and API 30 update checks run separately. The guest enforces emulator identity, package, UID, signer, installed bytes and process-specific evidence before accepting each phase.

## Independent findings and corrections

Session `/root/sqlite_review` reviewed the runner in separate passes. Each revision below kept product `c54d9ce46977b4030ebd159972d1765a2027b199` unchanged.

1. **High, mismatch caught.** In [49680822010](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49680822010), the default debug certificates differed between builds. The previous digest started with 04b5a728 and candidate with 0891f65d. The [next run](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49681130235) reproduced the mismatch. Both stopped before installation. The reviewer matched the twelve members of the first archive `45be4f7e58a4a015fde8abb156779e914d5305886c672d7c2c540ee21b7a0903` and log `70ffe4f1824e182017ec65b8ddfcaa762112be42772dc6ac0dd32dd39843de28`. The [build driver](cache_build.sh) now creates one two-day U2 test signer and verifies each APK against the generated alias. Local `U2_PRODUCT_UPDATE=1 python3 -B prepare_product.py <revision>` and `python3 -B flutter/tool/verify_storage_source.py` verified 602 inputs and 51 storage files per side. The projected Gradle files matched `cd0056a6057c305950bfcce3fe8852e7bced41c54b61e8ccecf7361a07e713f0`.
2. **High, receipt selection corrected.** At `6ae53fe1ddb224182df9762ee8337d151a48a3b9` the third field was a PID. Counting it as an APK digest would reject four fresh launches. Initial verdict **needs_revision, 86/100, −14**. Revision `0466478b0c3bf3b8328d44a4eb918fa093053f2a` checks four distinct PIDs and ordered previous, candidate, previous and previous hashes. Five author controls passed. The reviewer checked all sixteen two-hash patterns and missing, extra and repeated PID cases.
3. **Signer label.** [49678593022](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49678593022) and [49678861853](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49678861853) stopped before the guest because Build Tools emitted a V2 signer label. The reviewer confirmed the first archive `fffefc67d52fd1f6757211ba155ac69e20202b17347309992191da6faee9d828` contained the digest but an empty extracted signer. Revision `78e3f9d1b1de0049a0365587d67951821a0f9d23` uses the U2 certificate digest extraction. **Targeted static PASS, 97/100.** The remaining −3 was the risk of waiting for a displayed frame in a headless test. Revision `637674373809f2fecb193fc07fd681dd473f0d0f` adopted U2's activity launch and retained mandatory live PID and SQL checks.
4. **Final static check.** Remote `dd0f49015479cc42510df47c970693f65ea19bf7`, tree `1663d659381be08378e79e27824475708310e2b3`. **Static PASS, 100/100, no deductions.** The reviewer compared U2 preparation and boot fences, both synthetic projections and failure records using Git, gh api/run, SHA-256, bash -n, awk, rg, sed and read-only Python archive checks. No independent signing, Android execution, provider or release verification. Full forward patch SHA-256 `c6ae1d33fa087fc3cee925ba2a280eb7b736bb6c9a6eeb8e6f292563f41c38ff` from 1ac8f748 through dd0f4901, applied in reverse, restored predecessor tree `ccf6da5cddac5da8efbf56cff9705480cfb5e2cc` in a separate Git index.

| Input | Reviewed SHA-256 |
|---|---|
| Workflow | `6e1605e4ae956c8b6cf22bbf9a19408fdfee9dd609f26bac38b4e44f398141a2` |
| Dart probe | `7b171c982946b8d5eb6135379910631fd4ca35f11b22f1be013c6344e8aa56fa` |
| Initial build | `75151d49fbccae3675047f80b08a2001b3a8025d203c596c941ca9c47887e186` |
| Initial guest | `dfd15114714d66dd5a43345fa9af05034d5341f2a16d4ef5ef59bd8a13320656` |
| Build at 78e3f9d1 | `1b774b77285678e69215693d5ed5960df0eed6c240c5c619b7acc739e08120e8` |
| Guest at 78e3f9d1 | `7df98af08ec9efca398bb78aac06a2e8dbb1aa7177fb45d0b909af90a5732b3d` |
| Build at dd0f4901 | `6000ecaadee6e0c28a9184f30cf59432d6edaa15eafaf141834b84f6031df04a` |
| Guest at dd0f4901 | `5e190b66cd990e12a41519834e3ef0a39a1b9ae8e89f9f4af19b8b93da16ca1d` |

## Hosted guest results

[Run 49683577964](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49683577964/job/153038987831) passed at dd0f4901 in the offline Android API 30 x86_64 emulator. The [five run records](guest.json) include all attempts and the SHA-256 of each [receipt](guest-receipts.zip). Both builds used version code 122 and disposable signer `9cac694c52d986bc71b5f3d59c1611b50e2341ae04e123dbfdbda33c18136518`. The installed bytes matched the selected APK on every launch. One UID (10130) survived four processes.

| Process | Installed APK | Verified state |
|---|---|---|
| 2256 | Previous | Seeded v1 row 41 and a separate fresh v3 cache with row 1 |
| 2393 | Candidate | Moved legacy.db to application support, migrated to v3, edited row 1 and inserted row 42 |
| 2506 | Identical previous APK | Reopened both caches with the accepted values and all eleven committed writes |
| 2599 | Cold reopen without reinstall | Repeated the checks and removed the test package after verification |

The migrated key matched the URL. Row 41 retained a null length. New and edited files matched their stored paths, contents and lengths of three and six bytes. The migrated database had one non-unique key index. Fresh databases created by either version had no index. The probe compared all eight raw and batch writes using END and END TRANSACTION, including subsequent writes, and three serialized inserts. A forced rollback discarded the extra insert and restored the deleted cache rows. The four phase files count once each even though the runner echoes matched lines again.

| Record | SHA-256 |
|---|---|
| Previous probe APK | `cbd3231a0725df2b6fc7d5247739a1dcc78e8cf3e8a1766f44c1ce55825a5a4f` |
| Candidate probe APK | `2548b21817b716e9c5e792028c3ce286ea25cecd62a2955c3c977ce3b3413260` |
| Job log | `5814e6727185360b84572d3f1be32bd9fc5528cc22cdae0f7be39220d3ceae30` |
| Archive 16949300056 | `9819d00d2491e6a5b786758b9da6902b45b931749126b8c71d27fa9b9b8732d3` |
| Five run records | `22628e29e44e8da926fdaebe3f67d77a255b4237923dcd9f59c1997b49d35d88` |

Session `/root/sqlite_review` independently verified the five GitHub job logs and archives, all 55 members across attempts and the 19 final records. **Hosted SQLite PASS, 99/100.** High signer findings were resolved before installation. A one-point wording deduction on the reviewed draft `6459a1ca281a7d8bebd0acc48b6494a44dc11c9d37d805d372d3e410e37277cc` led to two clarifications here. Eleven writes survived, and the Git digest identifies the forward patch applied in reverse. The reviewer checked the Android registrar and plugin bindings, loopback-only namespace, installed hashes, database observations and uninstall. The archive contains no APK, key or credential. The reviewer used Git show, rev-parse, ls-remote and diff, gh run view and api, SHA-256, unzip, jq, rg, sed and read-only Python comparisons. No independent rebuild, emulator launch, live database or provider operation. Physical-device and field checks remain open.
