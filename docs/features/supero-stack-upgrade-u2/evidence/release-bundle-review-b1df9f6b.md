# Independent U2 emitted AAB review

**Pass, 100/100 for emitted-bundle verification.** Review of commit `b1df9f6b41fa9c3f85962b77e873ac7e38d682e8` closes the single outstanding finding from the phase 7 review at 19e7c165. The independently inspected release job concluded success. Reviewer session `/root/u2_implementation_audit`, separate from the implementation author `/root`. Existing issue #7, registered mono-spec task `supero-stack-upgrade-u2`, queue job `job_20261206T125459Z_a6bedaef26d6`. [Release job 146168953186](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47676984797/job/146168953186)

## Findings and scope

No critical, high or medium findings. The actual AAB went through strict certificate verification, direct manifest extraction and package-content inspection. Its checksum appeared both after compilation and after inspection. One informational tooling limit is recorded below. The parent author must record this separately identified run in the current result for final phase 7 revalidation.

Git shows exactly one workflow modification from 19e7c165: 28 added verification lines, unchanged product tree `c3ed0f8ef30585b485aa1f1d0e3d3f2da0d5b0df` and vendor tree `d1675153ead4c821370d9a318e5398af565b75a7`. I confirmed the exact workflow SHA-256 `caeafff94268ad23a686d2b4b3ff2817a69d383608f81e08e355e8c78337cbf8`, shared binary verifier `e3623a2281241f66605271491f993c27d13ebbd0af11050514cf372dbf67edd6` and unchanged API 24 driver `c5deb689bea8ba072ebad20c1853f2743681cdbec8ba197be8ca561a5f95e327`. The approved specification and plan remain unchanged at `ea194b3a2c8dfda67308afe1a2b7e5f331b58d3dcd82626709f749a56fc973be` and `3af213242cea1216eeaf1de33768eb40962972b30e36c6454f01a4cfb1e1e8b4`.

## Observed evidence

I independently fetched GitHub's completed run state, exact job log and Google's public bundletool release metadata. I parsed measured lines separately from echoed workflow commands and checked their order within the new AAB verification stage.

- JDK 17 `jarsigner -verify -strict` opened the emitted AAB with the disposable signer as a trust anchor and returned success. The log records `jar verified.`. The certificate extracted by `keytool -printcert -jarfile` matched the separate signed release APK certificate from Android's apksigner. This verifies the original bundle signature independently of the generated universal APK.
- Google's bundletool 1.18.3 release asset reports SHA-256 `a099cfa1543f55593bc2ed16a70a7c67fe54b1747bb7301f37fdfd6d91028e29`, matching the checked workflow pin and the hosted hash verification. Bundletool validated the emitted AAB, directly dumped its base module manifest, and generated a universal APK from that bundle. The universal package badging reports `com.tk_lck.supero`, versionName 1.5.9, versionCode 122, compileSdk 37. The directly extracted manifest passed minSdk 24, targetSdk 36, disabled backup, synthetic provider configuration and exported Kakao callback filter checks.
- The bundle-derived resource table passed synthetic identity checks, and the bundle-derived DEX passed the real Flutter launcher, Kakao receiver and forwarding class checks. The optimized Room implementation had its expected superclass and public no-argument constructor. Both verification messages appeared after the AAB signature check and before the second original AAB hash. The separately built release APK went through its own subsequent inspection and minimum-API run.
- The hosted job passed 43 app tests, release APK/AAB compilation and release lint. The API 24 driver then recorded genuine first-launch PID 2651, cold PID 2754, and typed denial in PID 2874. The two API 30 install-over runs remain independently verified at the identical app/vendor/update-driver revisions in the 19e7c165 review.

| Job result | Raw SHA-256 |
|---|---|
| Release APK | `2ba82f0e72a698bff53c958d5db4d8043b876b2adf3a3ebe6bd0bed8cbf3a9cf` |
| Original emitted and verified AAB | `02fc264612f33881a89e7999337d2629ae0e7d865b1bb62a600e6ad5ad4ea340` |
| Matching APK and original AAB signer certificate | `7e28d2a511ba1db56ea14badc3bc8a116f5d598efc75260eeeddf9007cb7a11c` |
| Direct base-module manifest XML | `73b132eec7fe201245907a26c21875033fe8d1326702910763223906897f0aba` |
| Bundle-derived universal APK resource dump | `23cfb4b2be7dee575779be8ee20d805f26f5451b3ffe0e6d372c20376e587230` |
| Bundle-derived universal APK | `72c72608fbaec0055fece819de2cacf7168caa456692168056efc45d8b022041` |
| Release lint report | `a69ecb171bea9d40de22744c85220b4a4ea12f5a25ce7976d67f2c88c9195334` |
| Complete raw Actions job log | `8b8ea673416414b771bef0a558a7a726692138f2f65e4959e90dfd3ae988befd` |
| Reviewer's independent output receipt / receipt parser | `a2e3a02ced508afe5dd268f291f7a58cd459758401ed53b2a17750c0d6896fc4` / `552c4296060f9a6e0e494dca8f1b00c17fcd9e8657f7876ed4d116e72d1904a2` |

**Verification limits.** Jarsigner reported that POSIX permission/symlink metadata is outside the signature. It also reported that Java's streaming JarInputStream view cannot find the archive manifest and listed 858 entries signed in the JarFile view but unsigned in that streaming view. The strict file verification returned success against the same disposable certificate as the APK. Bundletool validated and processed the file. The SDK command-line tools also warned about encountered version-4 SDK XML versus their stated version-3 reader. Retain these as constraints on the verified tooling paths. No live provider, release signing lineage, deployment or store behavior was tested. I inspected the immutable source, raw hosted measurements, artifact relationships and assertions; I did not possess the ephemeral binaries or run bundletool locally on those bytes.

The adherence to the exact source and tool pin scores 20/20, strict AAB/signer identity 25/25, direct manifest and bundle-derived resource/DEX checks 35/35, and raw output, runtime and product continuity 20/20. Zero deductions within the assigned bundle gate. All review files are in `/Users/chanwook.lee/PJ/scratch/u2-aab-review-b1df9f6b.cvrS0i/`.
