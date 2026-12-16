# G1 and Android evidence at 0e313849

**Qualification remains blocked.** Of the 22 previously unbound predicates, 11 values match, five differ and six remain withheld. The [typed comparison](crosswalk.json) preserves the old group, member, predicate index, key path and expected value alongside each observation. No verdict carries forward. The [other 75 comparisons](../isolated-receipts-dec16/result.md) and their three missing records remain separate.

| Group | Equal | Different | Withheld | What changed or remains missing |
| --- | ---: | ---: | ---: | --- |
| G1/resolution | 0 | 2 | 1 | Both version sets changed. Online enforcement succeeded, but a clean cache was unproven. |
| G1/native-freeze | 7 | 2 | 5 | The raw Gradle graph and description of the method changed. Five outcome labels require independent qualification. |
| G3/android-release | 4 | 1 | 0 | Bundle manifest digest changed. SDK comparisons use two distinct sources. |

The input revision is 0e31384951e303098a5437b59f9e7d92edf5f806. The product fingerprint remains d2f9d9ea947231d82228c839180148b4a56cc651d0b979ff4616bdfc4eedfa7f. Backend files match 54dc721f. Flutter, third_party, U2 and U3 inputs and the two relevant build workflows match a78c1a74. The later update and forward-fix workflow changes are outside those product jobs. These are historical measurements on matching inputs. No build at the comparison revision is claimed.

## Resolution

[U1](../../../supero-stack-upgrade-u1/evidence/candidate-pip-freeze.txt) and the [Uvicorn image](../uvicorn-dec16/python-freeze.json) contain 103 and 104 pins respectively. Canonicalize package names case-insensitively and retain versions. The historical calculation reproduced the one additional pip pin. In the current comparison, 85 exact pairs remain common. Eighteen replacements put their old versions in missing_from_u9 and their new versions in missing_from_u1. The latter also includes pip 26.3. All 103 runtime lock entries and pip match installed-after.json, including the distribution metadata inventory. The recorded pip check found no broken requirements.

The [local archive](../image-cache-dec16/local.tar.gz) contains confirm.py, its completion marker and the enforced log. The checked online command implies exit 0. The projection cloned a populated cache and ran offline enforcement first. The directly recorded get exit belongs to that offline command. The Android job also proceeded past online enforcement under shell error checking, without documenting an empty Pub cache. Keep the historical clean-cache exit unbound. A future authorized clean projection needs before/after lock hashes, evidence of an initially empty cache, exact SDK and direct online exit and log.

## Native inputs

- The [two sanitized Flutter inventories](plugins.json) agree on 90 plugin identities and 89 dependency edges. Intersecting each package's dependencies with the plugin set reproduces the edges. The six platform lists contain 80 unique names, excluding ten wrappers from that union. Platform entries include 30 Android and 27 iOS. Both retained package graphs match all 239 locked versions. All 233 hosted cache checksum receipts match the lock. These are comparisons of retained metadata, without new archive downloads.
- The [Android release job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49801455418/job/153434398697) emitted u2-runtime.txt with SHA-256 27ffa056d711d8e116da471a2636389844841de6e5c5edadeace29854fa10ef7. Its 1,012 rows include 202 ordinary external, 560 repeated external, 213 constraints and 37 project rows. Every constraint has a selected coordinate. All 177 external coordinates match candidate.json exactly, with zero unclassified rows. The historical graph contained 178. Kotlin 2.4.20 and NDK 28.2.13676358 are source pins.
- The [iOS job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49801455360/job/153434398807) saved both product receipts before the simulator refusal. The hosted Pod lock matches the tracked bytes and all 52 root checksums, 71 specifications and 27 dependencies. SwiftPM was disabled for iOS. Each simulator arm64 and x86_64 and unsigned release arm64 linkage map matches the same 26 registered classes. This establishes neither a signed archive nor a successful simulator journey.
- Independent qualification must adjudicate the five native outcomes against the complete current inventories and limits. None follows from the matching values alone.

## Android package evidence

The [workflow](https://github.com/TaikoYamaguchi/sdb_trainer/blob/a78c1a74b66a3e16505d28cef55a31cd6e59bac0/.github/workflows/supero-u2-product.yml#L97-L124) dumps the AAB base manifest. Log line 3962 gives its SHA-256 efa726b6cee2b4aab8b94b451b8974619ff5b55c47a773ab9111200b09e09da0. The XML itself was unavailable. Minimum 24 and target 36 follow from the successful [manifest assertions](https://github.com/TaikoYamaguchi/sdb_trainer/blob/a78c1a74b66a3e16505d28cef55a31cd6e59bac0/docs/features/supero-stack-upgrade-u2/evidence/android-rehearsal/verify_product.py#L16-L22). Compile SDK 37 comes directly from the universal APK badging at line 3958, matching the [original bundle check](../native/review.md). The standalone APK reported 37 separately at line 2180. No compile value was read from the base XML.

The standalone APK certificate digest at line 2177 matches the explicit AAB comparison at line 3108. This was an ephemeral signer. Strict JAR verification printed success alongside warnings about unprotected POSIX attributes, a missing streaming manifest and 858 JarFile versus JarInputStream entry discrepancies. Keep those warnings open. Certificate equality alone cannot clear them. Bundletool listed four shared library filenames on each of three ABIs at lines 3505–3516. No per-library ELF hashes, ARM hardware results or release signing were obtained.

[Commands and rollback](commands.md) · [Scoped reviews](reviews.md) · [All outstanding groups](../matrix-dec16/result.md#two-failures-and-thirteen-blocked-groups)

The [unchanged gate](../matrix-dec16/gate.txt) still reports stale candidate and pending independent qualification. Firebase Admin 7.8.0 and HTTPX 0.28.1 remain the engineering pair. Strict HTTPX 0.29.0 and the default analyzer with 194 infos still fail. Keep all 13 blocked groups, U3 refusal and earlier unconfirmed disposal open. No PR, release or operational readiness.
