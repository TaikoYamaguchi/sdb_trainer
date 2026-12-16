# Android update and forward-fix results

**Four hosted Android jobs passed on the first attempt. U9 qualification failed.** The [combined change](https://github.com/TaikoYamaguchi/sdb_trainer/compare/8a6dcfc83343c3ba387b1dfe299fa827d86f790e...a00c3acde03c1aa627a1a7646ed70d7cf2fe7533) covers only prior-build Maven reuse and its review trail. The [earlier three failures](../image-cache-dec16/hosted.md) remain part of the record.

## Resolution behavior

A hit on the public artifact cache still left Gradle dependent on remote metadata. The [control](control.md) recorded eight HEADs and eight checksum GETs with files present on both Gradle 8.4 and 9.5.0. For the included Flutter tools build only, the [fixture](fixture/reuse.py) now stages complete families matching the size and SHA-256 of each [public file](fixture/central.json). The [temporary hook](fixture/prior.gradle) allows only the selected versions and keeps the normal repositories. It applies only during 121. The cache action now uses restore-only mode with the cohort key. No new cache is published. Missing entries still require ordinary availability, so a cold or evicted cache can still encounter throttling.

In the [corrected offline run](corrected.tar.gz), both complete projections made zero requests against the loopback 429 fixture. All 12 component, variant and digest observations per Gradle version matched control. The synthetic plugin's POM imported the Kotlin BOM. Complete, missing-module and cold cases made 0, 4 and 2 Kotlin requests respectively. Each executed the plugin once. Unlisted plugin artifacts stayed on ordinary resolution. Corruption, links and wrapper mismatches were rejected. Both Gradle controls reverted to the original files-only request sets after [inverse verification](../../recovery.md). These are bounded resolution tests. The hosted logs do not measure total requests or prove the cause of success.

## Hosted evidence at a00c3acd

| Job | Verified outcome |
| --- | --- |
| [CBC update](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49812036466/job/153471364794) and [GCM update](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49812036466/job/153471364249) | Per job, distinct APK digests, same test signer, com.tk_lck.supero 121 → 122. Ten linked process observations cover both prior states, closed outage, retry, restore, logout, revoked restart and expiry. The timer changed from present to absent, both channel comparisons held and both test uninstalls succeeded. |
| [CBC forward](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49812037794/job/153471364969) and [GCM forward](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49812037794/job/153471365570) | Per job, the affected widget control failed as expected and the repair passed. One test signer and UID across 121 → 122 → 123 → 123. Three distinct APKs. Five process observations, one workout create and one edit, restored weight 52, downgrade refused, two successful repaired reads and one successful uninstall. |
| [U9](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49812036514/job/153471366042) | G0 64 + 12 refusals and 11 checker cases passed. All 18 decision lines match local output. Exit 1 retains candidate drift, independent qualification pending, strict G1 and default G3 failures and 13 blocked groups. |

Both CBC jobs admitted all eight files. Both GCM jobs admitted five files for javawriter and Kotlin, leaving ASM on standard resolution. The [job records](hosted.json) show exact v1 keys, activation and hook removal, no reported 429 or throttle waits, API 30 isolation and runner cleanup messages. Successful scripts include network namespace removal. VM destruction was not independently observed.

Keep Firebase Admin 7.8.0 / HTTPX 0.28.1 for engineering. No change to the 194 analyzer infos, G7 findings, signing, physical upgrades, identity, real providers, operations, representative recovery and performance or auxiliary requirements. Neither iOS workflow ran. U3 creation remains refused and historical disposal unconfirmed. No PR, waiver, merge, deployment or release.

[Commands](commands.md) · [Control review](control-review.md) · [Plan review](plan-review.json) · [Product, correction and dispatch reviews](prior-review.md)
