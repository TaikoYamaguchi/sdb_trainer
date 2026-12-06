# Independent native storage diagnostic checkpoint

Session `/root/storage_patch_review` reviewed immutable commit `cbf3006c2f1ad10faabd1b21b1f4411f68900c2b` for the U2 native storage adoption gate. The approved spec and plan are unchanged from the preceding f304b154 report, SHA-256 `1dd2fa67e9f0f1d197190717b39524ca7dd962608fd4bd8bd89a0df3f2bba3a8`.

## Findings

1. **Blocker — Both updated apps reach account activation and fail the exact durable disk comparison.** In the isolated API 30 paired run, matching signers, package and version checks passed. Each prior fixture seeded then recovered five synthetic records on cold start. Both updated apps then passed the legacy session snapshot and sentinel checks and reached `activateSession`. Both returned the fixed category `Unverified disk commit. Restart to retry.`. No new session was acknowledged. Subsequent candidate revocation and cold verification were unexecuted. [10.0.0 job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47656607954/job/146104376047) [9.2.2 job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47656607954/job/146104376303)
2. **High — The new ciphertext encoding changes its serialized content in AOSP SharedPreferences.** The local seal emits `Base64.DEFAULT` with a terminal LF. Android's `SharedPreferencesImpl` uses indented XML. `FastXmlSerializer.text` sets its line-start flag for text ending in LF, then its closing tag adds indentation. An independent host experiment compiled the exact API 30 AOSP Base64 and FastXmlSerializer sources and used the same writer options and a benign sentinel. With DEFAULT, length 37 became 41 after XML readback. With NO_WRAP, 36 bytes remained 36. Both decoded to the same original payload. Store newly generated envelopes without a terminal newline and retain strict full readback. Earlier ciphertext remains readable by the existing decoder. [SharedPreferencesImpl](https://android.googlesource.com/platform/frameworks/base/+/refs/tags/android-11.0.0_r1/core/java/android/app/SharedPreferencesImpl.java) [XmlUtils](https://android.googlesource.com/platform/frameworks/base/+/refs/tags/android-11.0.0_r1/core/java/com/android/internal/util/XmlUtils.java) [FastXmlSerializer](https://android.googlesource.com/platform/frameworks/base/+/refs/tags/android-11.0.0_r1/core/java/com/android/internal/util/FastXmlSerializer.java)

The diagnostic change limits both the fixed error-code details and synthetic tracing. A javac syntax-tree scan found exactly 76 invariant call sites, all using literal labels, and one construction of the typed exception. Other failure details contain the exception class or numeric errno. Device logs identify the operation. The archive and all 51 local files were independently compared, and changing one scratch byte made the verifier fail. Both public SDK 24/37.0 six-source javac checks and all 13 host assertions passed.

| Rehearsal | Prior APK SHA-256 | Candidate APK SHA-256 | Pair signing certificate SHA-256 |
| --- | --- | --- | --- |
| 10.0.0 | 8cc138cffec70519792f299cbc8d059c9495a894e2882b8ef3305811051a2634 | a2d8fa40605d994793c3dbe3cf266f956575e2b3ddb110e4f75b69d74111da92 | 5d461534b4c08f01166547489bc3332c44e48b1d0c3e1ec205cf80ca5f90295c |
| 9.2.2 | 85f2f60e69cf41a9bc0a7b65b13a15f4ed337af004364f2df7ed2626a93a410d | 4b27e213b91633aaf28f9aa301f57e0d4ed01a2111970404c58d1869bcd03506 | 9add70e2828e81767ce118c7df1b6f538b21fdbade8b13821d2a8ee3444a0e7f |

| Artifact | Raw SHA-256 |
| --- | --- |
| Source manifest | 8878d302580092fd3f1cdae87f1c4a1a22f51a17b7773be9f9d122f2610caea7 |
| Seven-file normalized delta | 96d07951c223081aed26f48eebaea571b178efafefcfc5a33f99d77e7590e0ed |
| Rehearsal storage_main.dart | 90e85d29abe6b0261138c7f83c8ec75c015396e35d13d9a028be799cacc28132 |
| Official API 30 Base64.java | bd7b1e83953dda51fda1b96b5211cf43e375105db8f7f5a6dd678efb57fb3364 |
| Official API 30 FastXmlSerializer.java | 59e3643b84141ecbae0cd66cef8c847167146a9b7b6fd3f9bcaa3c43abd5ca52 |
| Independent XML test harness | 8ea8b703c5ddfd42f59af833f8d6c6a88f2d8528e841f793252e9c321c3c579c |

**Verdict — NEEDS_REVISION, 68/100.** Deductions are 22 for both failed native account/update outcomes and 10 for remaining device-failure and product-route contracts. The API 30 host demonstration explains a concrete source defect. Verification of its repair requires the exact repaired build on both real synthetic guests. Product APK/AAB, real route/provider behavior and forced failure/retry remain separately verifiable. No reviewed input was changed, and this report advances no PlaySpec gate.
