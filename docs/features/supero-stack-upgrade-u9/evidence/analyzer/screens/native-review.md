# Independent hosted native review of the Flutter screen candidate

Session `/root/screen_plan_review` verified issue #14 product `5dc09dd8ba11078c0f0d6b89b277fb85aee5fbb9`, tree `75fbccabd0c5d5df5ba97f0b520930070a720b69`, Flutter lib tree `5a7e5c8ff8ca81614b64f80bfc76c4062b4c35ce`. The Android product, both API 30 upgrades and both iOS build targets passed their scoped checks. Overall U9 qualification remains **BLOCKED**.

| Check | Observed evidence |
| --- | --- |
| Android APK/AAB and API 24 | Release APK SHA-256 `b202992146d1a617f4bc049a9d31bf4015cf388ed839e3b8218d7b33ce7c8098`, AAB `68c3b11e9cfa3335cb9986606b2d74cd087ec8a7fe07f429fb9aa4d57dc476b3`, bundle-derived universal APK `23955fc5ffb5b13acc82faddcca1193d981c637c5a2fe66402fb1475cbfa9a9e`. Tests reported 61 passes with 37 distinct expected names visible in the concurrent text log. First and cold launches reached the login screen in separate processes (2668, 2772). The cancellation probe observed a native Kakao request and typed denial in process 2894. Optimized WorkDatabase, application identity, and a shared disposable signer for APK/AAB were checked. [Job 146793593272](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47866353034/job/146793593272) |
| Android API 30 CBC | Both normal and expired cohorts upgraded from 1.5.8 build 121 to 1.5.9 build 122. Both APKs have signer SHA-256 `36cc7ac556096e4964cfafe25629319ca4ea3c2c1f93d274c2041da4feaf3ddb`. All eleven ordered app assertions, per-scenario channel settings and the timer present-to-absent transition were observed. [Job 146793599304](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47866353295/job/146793599304) |
| Android API 30 GCM | Both cohorts upgraded between builds 121 and 122 of version 1.5.9 with signer SHA-256 `f2cee606cf2f4b121d4bc63af7e875eaf8c75a3bf020ed2bab9104bc4cab1065`. This execution supplied its own eleven assertions, matching channel settings and timer transition. [Job 146793599893](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47866353295/job/146793599893) |
| iOS | The job reported 61 tests passed, with 61 distinct original identities in its log. The locked Podfile matched Git. The simulator receipt lists 44 Mach-O images and the unsigned device receipt 42, each with 26 registered plugins. I verified platform, architecture and minimum OS at or below 15.0. Device Runner SHA-256 `a69b05fdd60252ad00841aaf276f8ab48a98820c64fb24ef51c7e86f551c2334`. [Job 146793592689](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47866353230/job/146793592689) |
| U9 | Both preconnection runs and eleven checker cases passed. Qualification exited 1 and listed G1/all-latest and G3/analyzer failures, 13 blocked rows, changed candidate and pending candidate-wide independent qualification. [Job 146793593148](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47866353072/job/146793593148) |

## Findings and limits

1. **Release blocker.** Required U9 inputs still include signed physical Android/iOS clients, test-only provider accounts, representative database recovery and staging load, advisory and rollback dispositions, and auxiliary evidence. Native receipts establish only the hosted build and rehearsal outcomes.

2. **Execution history.** The four native jobs completed on their first attempts.

3. **Artifact coverage.** I checked all 4 uploaded archives against GitHub's recorded byte sizes and SHA-256 digests and computed hashes for 13 members. Android artifact uploads contain dependency graphs and inventories. The release APK and AAB digests come from the builder log. The Maven inventories contained 178 control and 177 candidate modules. The iOS archive contains verification receipts for the simulator and no-codesign device Runner.app. Physical installation, distribution signing and external delivery remain open.

The hosted verification rubric passed 10 of 10 checks. Raw workflow, job, input and archive hashes, per-cohort markers, attempts and exact verification commands are in [the machine receipt](native.json), SHA-256 `288c2158819a800cfb247831f35221fe4424d676ddb8509dccde14c946e77867`.
