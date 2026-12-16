# Independent hosted mobile review

Session `/root/transitive_native` checked product `c54d9ce46977b4030ebd159972d1765a2027b199`, predecessor `1ac8f7484a71af735524fc816364a077aae00c04` and plan `c96dd0d96d23e418f53479bdafa9967352b18696` (amendment SHA-256 `f070a7733dd1d1bbe82f676267c6094346f578798a46fc096cb8ebce5d3bf8d3`). **Scoped Android release, iOS, normal CBC/GCM and forward GCM PASS, 99/100.**

1. **High release findings.** The selected nanopb 3.30910.0 resolves to upstream 0.3.9.10, within [GHSA-p24j-vqcp-x988](https://github.com/advisories/GHSA-p24j-vqcp-x988) and [GHSA-9w99-4pfq-6396](https://github.com/advisories/GHSA-9w99-4pfq-6396). Assess applicability and resolve both before release. OSV rejected the CocoaPods ecosystem with HTTP 400. No matches on commit queries cannot clear the advisories. Physical devices, signed release, authorized providers and operational gates remain open.
2. **Initial forward CBC failure.** Job 153020074759 hit HTTP 429 from Maven Central while resolving the prior app build. Only failed jobs were retried at the same revision. Forward GCM 153020074360 retained the same log digest under 153030414069 and counts once. The GCM recovery preserved one UID, three distinct APKs across 121 → 122 → 123 → 123 and five chained processes with one write and two read markers.
3. **Low, −1.** The Android expanded reporter displayed 53 original names alongside 61 passes. iOS displayed all 61. The local machine logs establish all 61 identities separately.
4. **Build and update checks.** The [Android release](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49678186051) APK and AAB shared the disposable signer. The API 24 guest recorded distinct first, cold and cancel processes with typed cancellation. [Normal API 30 updates](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49678186045) retained the signer for each pair, ten chained processes each, matching channels, timer removal, outage/retry, logout, expiry and revocation. The [iOS job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49678186105) verified deployment-mode Pods, two lock checks, 26 registrations, iOS 15.0 floor, generated identity settings and reversed callback scheme, GoogleSignInPlugin and SqflitePlugin, 44 simulator and 42 unsigned device Mach-O entries.
5. **Dependency checks.** All 177 adjacent modules and 130 AARs matched per release/debug classpath, including Ads, UMP and Guava. The historical 178-module inventory and immediate predecessor matched the earlier publication. The reviewer fetched twelve originals totaling 572,275,633 bytes and reproduced all 191 Maven OSV queries. Three matches concerned historical Guava 31.1-android only. All 25 public podspec hashes matched the 52-root lock. Eleven GitHub advisory lists and four OSV commit queries matched. The identity receipt verifies all six plugin inventories and four native images per Apple target.

The reviewer used Git show/diff, gh api, SHA-256, unzip, jq, rg, Ruby YAML and read-only Python archive, public registry, GitHub and log checks. All four archive hashes, individual members and raw logs matched. A first OSV checksum comparison used sorted keys. Preserving the original wire order reproduced both hashes. No runtime or CI dispatch, device or provider operation occurred in review. Binary observations come from hosted logs and receipts. The SQLite and remote publication reviews are separate.

| Record | SHA-256 |
|---|---|
| Flutter lock | `23ed15491983ec740c258e5f19c704c8b1879d95218c070e4179ee725989c786` |
| Pod lock | `d9c7152cbaf3e923a56ecae69948c3d5e8190325a376c3fdf8747137e07967db` |
| Release APK | `f5b7a6f44f754bc2c1a2c4d9a8ea931dfae14fd1512de80d99185e6630e26c26` |
| Release AAB | `f6d9098afcf0b461c20f43a6a1f4fdc3cc621fb6e225b3c49717b5f3e723e7d6` |
| GoogleSignIn 10.1.0 device | `73e922706480ea7a390fc394840991f965c6ed238f035aff2d9ff8613c7433d1` |
| GoogleSignIn simulator | `04ce066cf71a9f89d6d4109ba44a92580c15785fc7f194fdc1bdbd938a644081` |
| Identity | `91efe42ba142fd6b9a05bed86ba6e316cdae0c4d3cfa986e96aa13f9e706494b` |
| Maven advisory | `4a65496697982b980f0217d17a18b19508ebc5c7ca1fd068579108df5e8b541a` |
| CocoaPods audit | `0ad6a8f6346a3d7e00d6cdf2f367ceda0de5feeb282316ae8193f55a59119716` |
| Commit OSV | `ca8ae24a087778f313bd64750b386a6769d61fc7ae02fe62b4bfaa572d28ca33` |

## Completed forward recovery and archive verification

The same reviewer verified [attempt 2](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49678186106/attempts/2) at the identical product. **Hosted and native PASS, 99/100.** The one-point reporter limitation above remains. CBC retry job 153030410448 matched its live log. The previous widget failed after removal, the repair passed all three controls and the same synthetic record survived two cold reads and a refused downgrade. The receiver recorded one create and one edit. The retained GCM job has exactly the same output as attempt 1.

The reviewer verified 29 Git input hashes, four collector programs, all 15 native members, nine job records, four archives and 20 archive members. The author ran `python3 -B discover.py`, `python3 -B fetch.py --fresh`, `python3 -B review_mobile.py`, `python3 -B identity.py`, `python3 -B maven_review.py`, `python3 -B pods.py` and `python3 -B git-osv.py`. The retry used `gh run rerun 49678186106 --failed -R TaikoYamaguchi/sdb_trainer`. The collector's independent_public_originals field holds downloads from upstream. Independent verification used a separate session. No release or SQLite approval is implied.

| Evidence | SHA-256 |
|---|---|
| [Hosted observations including raw log digests](hosted.json.gz) | `c711827d2527788ec74d48a7de0d4b7e9eaa08a2ccc4b58fcb14ae78f06bc575` |
| [Native package records and collector sources](native.tar.gz) | `a5d98e74dfa2ed54d08394e7c5c130f83aae138fc6fed67fdde7774f1942e637` |
| [Member hashes](native-members.json) | `4f59ca3aa52d6a4222a6dd08565eaa80d3708ac48c3c6ce3b7b3a61bfea0fd12` |
| CBC repair retry log | `7b49f1932cdd40b4b7a79f91821385747f5fdc8aba2349a5589d30a80e103080` |
