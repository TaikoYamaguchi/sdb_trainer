# Independent Android Guava qualification review

Reviewed candidate `695d36ea1bc97b0e4213da476ce940e5366a351a`, product commit `4809581bff0af9a556d7239b8cd33fa5b83b9fb9`, control `db32ba0ec848743e82e9f6db6f63e92edfc235b1`. Separate read-only reviewer session `/root/android_qualification_review`. The scope follows the [owner decision](https://github.com/TaikoYamaguchi/sdb_trainer/issues/14#issuecomment-7479581700) and [plan revision e9845581](https://github.com/TaikoYamaguchi/sdb_trainer/blob/e9845581d43a25fa5eeb7c0a6beca79433fa9176/docs/features/supero-stack-upgrade-u9/plan.md). The plan SHA-256 was `b69e3be836c867b6531d216a9d3ab99af3f72352be82758e5f4fecf4750681cf`.

**Verdict.** Accept the scoped Android Guava remediation and its hosted observations. Overall U9 remains blocked. No scoped implementation defect or unexplained graph delta was found. All six changed files, including both user-facing results, at revision `2ac575bccfbcac249f39a2d6678dcffb89317e5b` are approved within that scope. There are zero outstanding scoped correction requests.

## Findings in severity order

1. **P1 · U9 blocked.** Candidate run 47804929710, job 146580278523, exited 1 with the messages “candidate changed” and “independent qualification pending,” two recorded FAIL rows and thirteen recorded BLOCKED rows. G1/all-latest and G3/analyzer are outstanding historical failures. Signed devices and iOS archive, field update/provider/account behavior, representative recovery and load, full advisory disposition, old-client backout, operational and auxiliary evidence remain open. The favorable Android evidence supports only the observed slice. [U9 job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47804929710/job/146580278523)
2. **P3 · Binary verification limit.** Independent review downloaded and hashed the original dependency-graph archives. The runner recorded digests of the application APK, AAB and cohort APKs. Those binaries were ephemeral. I verified the job steps, hash commands, signing, bundle validation, package checks, and runtime hash checks. Downloading and rehashing those application binary bytes locally was unavailable.
3. **Informational · Platform tooling.** Strict jarsigner reported its usual POSIX attributes and JarFile/JarInputStream warnings and exited successfully. API 24 lacked one optional `resolve-activity` command. The prior hosted control run also recorded both conditions. The tested native cancellation path completed on the candidate. Production signing, real providers, physical devices, and unexercised measurement paths remain outside these observations.

## Product boundary and replay

The product commit changed one file by five added lines, declaring an Android app implementation dependency constraint. A Gradle constraint alone does not add the library. The `compileSdk 37`, minimum 24, target 36, provider configuration, both platform lockfiles and update harnesses are identical to control. The same runner compiled the candidate and resolved both the candidate and control release graphs in separate allowlisted app projections. Its Gradle release attributes match by exact key/value across both graphs. AGP 9.3.3, Android JVM platform and Java runtime usage are present. Both graph reports resolved completely.

| Reviewed input | SHA-256 |
|---|---|
| flutter/android/app/build.gradle | 8f0d19d8cae66097da7000d7bb45ea344e0bb70c2ec7984252e612349e2b9503 |
| .github/workflows/supero-u2-product.yml | 1dc1dc3e709c9ba9e04223fd3befea67c58ddad088f7c0cc7ab604849c8f07d0 |
| inventory.init.gradle | d9424fa5a80e633f2e45b52a1bd91f86f521396204201b75e1aeb4e431f74c62 |
| paired-release.sh | 6fd195da7c7c950900dc1dab7bcc807e00b41afcd9b11e08f2b6e70c373789a9 |
| Historical control matrix | 63b735caf24cede8bd85c0e3ee7aa848f2b61d47d9b4264fd9b166cb03627c92 |
| Historical reviewer artifact | 7fe406c8a2c2b41c3e371a4cbe2dd3680b4d82ea51b0f8e15e0abd5153ec3ee9 |

I downloaded the historical artifact 16046844743, SHA-256 `776d4269d9db743bd6dc7427e57109bfca794aab5002d2e3776d38d483b31ecc`. Its raw graph hashed to `0f23f927d71fd138b2c4addee97ab1f7c2157c41992b4652a3bc0ab0b6b68c68`. My independent parser recovered all 178 coordinates and both 24.0.0 measurement parents. The new build-step graph 16053634497, archive `d06c26df0a9f65466b3dfa136096c86fced83ce1df91a68667ae6e95ecd2ce87`, raw `5d5d6a80bc25f5fc797c94669137b0292ce75a3cac9de2891251de3bc9cf853b`, independently reproduced the 177 GAVs in the paired candidate. [Historical artifact](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47792887245/artifacts/16046844743) · [Candidate build graph](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47804929706/artifacts/16053634497)

Paired artifact 16052788939, SHA-256 `cd001934e73ea6cf3748d517dfe3d395b96667c40ff2154064479b9104891da9`, contained both JSON inventories, two trees, two Guava insights, the frozen historical report and the exact reviewer-hashed collector. Control JSON `0c1e1f51ab843d0a1f942370ceb3fa3989dcd70cf2e3699d291a8ec2d4cb3331`. Candidate JSON `bf46ab831a543190749d599ebe8b5db683411c031bfc5afb4700654b9cccc76e`. The two independently parsed trees equal their JSON coordinate sets. The replay matches all 178 historical GAVs. The 172 shared GAV records are identical including selected variants, original files, classifiers, digest and metadata-only flags. The same 20 coordinates are metadata-only in both, including Firebase, coroutines and serialization BOMs. Original files total 170 and 169 respectively. [Paired inventories](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47804929706/artifacts/16052788939)

The new Guava Android runtime variant satisfies the 31.1 requests from measurement-api and measurement-impl through the app constraint. Its published Android runtime metadata directly requests failureaccess 1.0.3, Error Prone annotations 2.52.0, J2ObjC annotations 3.1, JSpecify 1.0.1 and the unchanged listenablefuture placeholder. Checker Qual disappears because it was an old Guava dependency with no remaining incoming request. jsr305 remains requested elsewhere. The complete original-file changes follow. I downloaded each of the eleven JARs and matched its byte length and SHA-256 against the corresponding real inventory.

| Side | Changed GAV | Original SHA-256 |
|---|---|---|
| control | [com.google.errorprone:error_prone_annotations:2.50.0](https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.50.0/error_prone_annotations-2.50.0.jar) | `4667724877f1d37a689202da191e23efa7657c62eef93ccdac406eccfe5cdd0a` |
| control | [com.google.guava:failureaccess:1.0.1](https://repo.maven.apache.org/maven2/com/google/guava/failureaccess/1.0.1/failureaccess-1.0.1.jar) | `a171ee4c734dd2da837e4b16be9df4661afab72a41adaf31eb84dfdaf936ca26` |
| control | [com.google.guava:guava:31.1-android](https://repo.maven.apache.org/maven2/com/google/guava/guava/31.1-android/guava-31.1-android.jar) | `32ac2ed709d96d278b5d2e3e5cea178fa4939939c525fb647532f013308db309` |
| control | [com.google.j2objc:j2objc-annotations:1.3](https://repo.maven.apache.org/maven2/com/google/j2objc/j2objc-annotations/1.3/j2objc-annotations-1.3.jar) | `21af30c92267bd6122c0e0b4d20cccb6641a37eaf956c6540ec471d584e64a7b` |
| control | [org.checkerframework:checker-qual:3.12.0](https://repo.maven.apache.org/maven2/org/checkerframework/checker-qual/3.12.0/checker-qual-3.12.0.jar) | `ff10785ac2a357ec5de9c293cb982a2cbb605c0309ea4cc1cb9b9bc6dbe7f3cb` |
| control | [org.jspecify:jspecify:1.0.0](https://repo.maven.apache.org/maven2/org/jspecify/jspecify/1.0.0/jspecify-1.0.0.jar) | `1fad6e6be7557781e4d33729d49ae1cdc8fdda6fe477bb0cc68ce351eafdfbab` |
| candidate | [com.google.errorprone:error_prone_annotations:2.52.0](https://repo.maven.apache.org/maven2/com/google/errorprone/error_prone_annotations/2.52.0/error_prone_annotations-2.52.0.jar) | `24822b246a2da324006fc5a1c940b1d2cf9cd716e530155c39fea695d5ab01c4` |
| candidate | [com.google.guava:failureaccess:1.0.3](https://repo.maven.apache.org/maven2/com/google/guava/failureaccess/1.0.3/failureaccess-1.0.3.jar) | `cbfc3906b19b8f55dd7cfd6dfe0aa4532e834250d7f080bd8d211a3e246b59cb` |
| candidate | [com.google.guava:guava:33.8.0-android](https://repo.maven.apache.org/maven2/com/google/guava/guava/33.8.0-android/guava-33.8.0-android.jar) | `c88b3bd93382316b00a387b629d2cc2620119e16c46554b07fa14e9aa07f990e` |
| candidate | [com.google.j2objc:j2objc-annotations:3.1](https://repo.maven.apache.org/maven2/com/google/j2objc/j2objc-annotations/3.1/j2objc-annotations-3.1.jar) | `84d3a150518485f8140ea99b8a985656749629f6433c92b80c75b36aba3b099b` |
| candidate | [org.jspecify:jspecify:1.0.1](https://repo.maven.apache.org/maven2/org/jspecify/jspecify/1.0.1/jspecify-1.0.1.jar) | `070d75f261fe4c5b8202508366715f7f2d4660f88c8ef7e6d3575e48c9683b66` |

Independent OSV batch checks on 2026-12-07T11:14:17.770624+00:00 covered all 177 new selections and six changed or removed old selections. Only old 31.1-android matched. GHSA-5mg8-w23w-74h3 (Low, CVE-2020-8908) and GHSA-7g45-4rm6-3mm3 (Moderate, CVE-2023-2976) have Android fixes at 32.0.0. GHSA-xxph-c9ww-hj94 (OSV High, CVE-2026-102554) has its Android fix at 33.7.2. Both 33.7.2-android and 33.8.0-android returned zero IDs in exact-version checks. The separate upstream low GHSA-v5x9-67m3-7m56 / CVE-2026-118042 uses JRE range wording. Its OSV ID lookup returned HTTP 404 during this review. Upstream's 33.8.0 release and fix commit also change Android LinkedHashMultimap. The hosted tests completed on the exercised routes. The earlier bounded symbol comparison left a Futures reference unresolved in both versions. Its runtime reachability remains unqualified. [OSV API](https://api.osv.dev/v1/querybatch) · [Upstream advisory](https://github.com/google/guava/security/advisories/GHSA-v5x9-67m3-7m56) · [Upstream fix](https://github.com/google/guava/commit/7cd44b3506796c329f450e053673b74bed9db108) · [Android API floor](https://github.com/google/guava/releases/tag/v33.7.0) · [Release](https://github.com/google/guava/releases/tag/v33.8.0)

## Hosted behavior

Every product and cohort job referenced the exact candidate at attempt 1. Product job 146580279235 returned success for all 12 reported steps, including ordinary Flutter test command with **61 passed**, release APK/AAB, lintVitalRelease, signature checks and bundletool validation. APK and the bundle-derived universal product reported minimum/target SDK 24/36, identity com.tk_lck.supero, and version code 122. API 24 launch evidence showed a visible login at fresh PIDs 2723 and 2830 for first/cold, and all four synthetic provider rejections before native invocation plus callback resolution at each PID. PID 2950 showed test provider denial and a typed Kakao cancellation. [Product job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47804929706/job/146580279235)

| Binary/identity | SHA-256 |
|---|---|
| Product APK | b7891282da161ba81eff2bba6a7b60684419dd00838a3a2971f79847e44c334e |
| Product AAB | e5823ed39f13c10abf94cc962ed758fc1c53e3377c0f8cf915c28e102b14bf30 |
| Bundle-derived universal APK | cedec00b77707c0a28786c67d4c8bc1ab639ed3372c9612bd2e0d6a6e689e586 |
| Product runner signer | cad5fbff5ef8a23c86b7c1fcfdb8eb005443c4938168f706d9efe4023e8d94b3 |
| CBC 9.2.2 prior APK | 5f049522a25dc9f2f3ad7624cc4152d25a57908480afeabe5dddf1ec1dff0d8a |
| CBC 9.2.2 updated APK | 8d441f436b62492005d6daaf808276427630ed36c3c8e3a9209f69604aa0c892 |
| CBC 9.2.2 shared signer | 9bdb9cd506a79fbd7e91be27df12d44ebdc7cb7341ee04668ff917e2a4ec72f5 |
| GCM 10.0.0 prior APK | 176ca79458c01d76203d4da92560b22da86a349c7537d1fb7143c6e01846e0ec |
| GCM 10.0.0 updated APK | fb88049b0672d49ab94b3b7b25ffcbdfe35a9595265e201ed5902b39e2583d39 |
| GCM 10.0.0 shared signer | 50d544dda400ba82254143f8774a269b155d9de682259a87622be3af20d84418 |

I parsed both API 30 job logs independently, checked package version 121→122 and matched both certificate digests within each pair. Each signed APK pair passed pre-install hash verification. In each cohort the ten fresh PID-bound launches exercised both scenarios, including prior seeding and cold state, outage closure then retry, retained account restoration, logout with timer creation/removal, cold signed-out revocation and the separate expired/revoked path. The regenerated notification channel state remained equal before and after each upgrade in both scenarios. The loopback-only API 24 and API 30 network checks succeeded. [CBC cohort](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47804929908/job/146580278560) · [GCM cohort](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47804929908/job/146580278903)


## Final evidence revision

I independently materialized all six files changed between the tested and reporting commits from immutable Git objects, verified their raw SHA-256 values, and compared the author’s recorded observations with the original archived bytes. The U9 product fingerprint for both revisions is `1cc4d91488ec2a3d3164b48ed48b1e5050bed0008d42be403366568591a8351c`. Both documents identify the 19 pass / 2 fail / 13 blocked matrix as the pre-constraint control and withhold wider qualification. The reports preserve the control's raw matrix and review hashes and the isolated rollback commit.

| Final evidence at 2ac575bccfbcac249f39a2d6678dcffb89317e5b | SHA-256 |
|---|---|
| docs/features/supero-stack-upgrade-u9/result.md | ced07f398fe8cfa99d9bdcf758f00f56be718cb28ebc4a94a7c242ea6f58443e |
| evidence/android-guava/result.md | a90daff040ae4abebaead7540823690281b9089716d413a7f834389fced893ba |
| evidence/android-guava/candidate.json.gz | 7eb585cf7d0086c5bb83dfa8c5cd17c2e93374ff61fdc13937cd4311294de74f |
| evidence/android-guava/control.json.gz | f7f87878c30e2dd25c1f528cb0a5acf696e7185cc6d6a42afbeb121561c70f50 |
| evidence/android-guava/comparison.json | 9061daaa43a15a98d11ef12eb683083b3230af182cd2d462ae48b555d3dca8f0 |
| evidence/android-guava/native-runs.json | 9869f06eb93656895e0138664f576bb3af3d1f4fbe2f797402bcc1c897ff3301 |

The two gzip extracts matched the independent GitHub inventory downloads byte for byte. Both paired trees reproduced all 1,012 displayed dependency lines of their respective compile graphs, including 975 Maven rows and 29 distinct local project identities. I verified all eight input hashes, changed GAVs, incoming edges with constraint flags, variant names, published bytes and dedicated checksum sidecars. The published data covered eleven changed JARs and both unchanged measurement AARs. All 183 OSV query identities and all three returned advisories, their aliases, severities, version ranges, and upstream advisory and release details matched independent requests. The 110 sequenced observations in native-runs.json matched the four GitHub job logs in order. I cross-checked each job’s step names, outcomes, timestamps, head, attempt and raw log digest. The standalone test for the U9 qualification validator passed all 11 cases. Shell syntax and diff whitespace checks passed.

The incidental iOS run also belonged to 695d36ea and succeeded on attempt 1. The log recorded 61 offline test passes, a simulator debug build with 44 validated Mach-O images and an unsigned iOS release build with 42. Each reported 26 registered plugins. Its raw log SHA-256 was `ba726125c43498a061f90084c8c5dfee14eafde6324bc370101d6685b684b3ce`. The final user-facing result accurately limits this to build evidence. [iOS job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47804929651/job/146580278677)

## Scoring and verification limits

Scoped evidence score **99/100**. Correctness 30/30, contracts 25/25, failure handling 20/20, testability/reproducibility 14/15, scope 10/10. Deducted one point for the unavailable original application binaries after the hosted jobs. No production or physical-device exercise was performed. The Go/No-Go remains blocked by G1/G3 failures and the outstanding required U9 field/operational criteria. Evidence and source validity are limited to the cited candidate, archived artifacts, exercised routes and the advisory services at the query time.

The reviewer scratch directory contains the independent comparison, fetched public originals and metadata, exact OSV responses, downloaded job metadata and logs, hash-bound observation receipts, and verifier programs. The compare and cohort checks used separate code from the author. Core scratch file hashes follow.

| Input or reviewer receipt | SHA-256 |
|---|---|
| product-job.log | 09066af30c0483192a809ac07b4231bf6101a76821a4b46a7ac538520be3459f |
| cbc-job.log | 23119a4b1142bdce2b85780c93fceed4aaac357868c080cc95238c2c6e543cfa |
| gcm-job.log | b321c201fdf1e4b0eaead4146b9edb6744b5b34cb80729fdb33c604c8e3d44f9 |
| u9-job.log | 5ee6ca9bd90a02b56bdb7479cbb599393023cbc2b98a336369d6472448799d2a |
| comparison.json | c27bd6f7160a7a0623bf8476b9bc264ecc57adb8e2e8a16c53c40dbc2c9dcf17 |
| all-maven-osv.json | 132650660a277ef43732a191b60e2fea46e7cf7a9de96c0317881ebf3b06b9b5 |
| product-verified.json | af8a6e2d1099df0f296e0fd1160ce7e170068fa5169f91305c40914368c5b11f |
| cbc-verified.json | f42e594db59c7a3d52f3ad93613b4c83da949936c6c105a03e3ab086de4c7730 |
| gcm-verified.json | 9cf628f737c325723f9024909ec720a9ce59ac882f9a07c9f83c46039dc7286c |
| compare.py | 7f0cdb0f724c61b2ed08a16d0b1faa97b756f746d79edcb7116b21156f0947e0 |
| cohort.py | 766846f0b669b7201ebb16025d107a4dab28583d381f7ea5ac3849e9e8a4b6b1 |
| product.py | 86e63a8f747271e00b114665d81050f97a8e97c9b81a5340225cb29a87b20809 |
| authored_check.py | f43a8ac07ed18e6da7efc2cc1222aa59bc1e0d5581932402a500ad64310eb70e |
