# Independent review of the prior Android laboratory fixture

Session `/root/u2_android_entry_review`, issue #7, task `supero-stack-upgrade-u2`. Reviewed revision `0b3aa8df93791b80ac2421acd661ee90a2d41983`; prior source `b1f1add7ec9d9ba1fe2ed5b77975696b34427f3f`, Flutter tree `129248e528cf65e4872217c70f43d1a9a1ad9390`.

**Verdict.** The isolated prior-fixture seed and prior cold restart passed on API 30 x86_64. The historical invalid-icon failure occurred on b59b2704. The reviewed change keeps the three named Android notification resources in the shrunk laboratory release and both channel checks now use a single matching line. Run 47649638169 finished successfully at the reviewed commit. [Hosted job 146082481844](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47649638169/job/146082481844)

The release uses the real 10.0.0 storage and 21.0.0 notification plugins, repository login storage writes, typed nested workout serialization sent to and loaded from the synthetic loopback receiver, workout provider, real theme preferences, app home-exercise list logic and the two Android notification channels. The privileged signer is disposable. The app’s full prior UI/startup and live provider implementations are outside this synthetic fixture. The driver supplies the synthetic server/account results and asserts prior app-owned state. The host logged a loopback-only network namespace. At 12:36:51 UTC the running guest reported API 30 and x86_64. Seed succeeded in app PID 2278; after force-stop the prior-cold run succeeded in PID 2359. Both `high_importance_channel` and `Supero` appear in the OS notification dump at importance 5.

**Findings, in severity order.** No blocking finding against this prior-only rehearsal. Medium limitation for future update evidence: only the prior build ran. There is no candidate installation, same-signer pair check, changed user channel setting, candidate logout/fault/retry or API 24 app run. Low evidence limitation: the hosted command checks the two channel IDs in the global OS dump; capture package-scoped before/after settings for the actual pair. The run did not retain artifacts; binary and signing digests are runner observations. Scored 97/100 for the prior fixture only, deducting two for channel attribution and one for absence of an independent binary rehash. No repository/store lineage or final gate approval is inferred.

| Bytes checked | SHA-256 |
|---|---|
| Prior signed APK (hosted) | `6b32cd8c5e6dde5df45c24fc148b034b62011ae7953a3a9eb722672126c3555f` |
| Signer certificate (hosted) | `c4b847382c171df08f795563bc350936a618dfd17120a338b69b13176085dbac` |
| Fixture package lock (hosted and reviewed) | `70e4de89c2f755a233d02e2274b334fa1124e00d638757fb351592fe6ac1ecc7` |
| Generated prior source inventory (hosted) | `503781d3da019882a20ac46970c9faab18489fe59f222fa3de58e7095acf8877` |
| Workflow | `ebcdb7aa5ddb4b93bcf18073325a922e0afad389eec1558ea3d7ccdfaaafa80d` |
| prepare_prior.py | `182740818b2752680b268ad75b5630be9bdc9bbc7ccfdb531b337c32ccda22a4` |
| device.sh | `ff1c326a00a30caa309565a30ecf34b4f33e529078ace455b37ddd085e156a22` |
| prior_main.dart | `580885b2046d40b99ba5b24f75b8ddfc5a97c8cbb4d2157869f7c3256c2117b6` |
| receiver.py | `251de5ae013d168ff232295d92f4475b35202f9531f3911084e986ff0c350127` |

Checked `git show`, `shasum -a 256`, `gh run view`, job logs and the run artifact list. The eventual combined prior/candidate rehearsal must create its own disposable signer and reuse it for both signed APKs in the same laboratory environment.
