# Valid CPU measurements, insufficient runner capacity

**G4 remains blocked.** At [80ec6447](https://github.com/TaikoYamaguchi/sdb_trainer/commit/80ec644795215a9c7a908103dea30e3726c02326), [the single new isolated job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49782466865/job/153368944754) reached the 30-round limit. The driver rejected the VM in 163.27 seconds, before its first simulator inventory. It created no device. There was no new cleanup obligation. No retry.

| Admission evidence | Observed on the new xcode-27 VM | Required |
| --- | --- | --- |
| Five-second CPU intervals | All 30 decoded, idle 0.00–36.85% | At least 40% idle |
| One-minute load | 15.22–59.23 on 3 CPUs | At most 4.50 |
| Pressure and disk | All 30 normal, minimum 44,889,890,816 bytes free | Normal and at least 16 GiB |
| Consecutive qualifying rounds | Zero, no inventory eligible | Three, each with successful inventory within 5 seconds |

[Hosted observations](hosted.json) include the selected source, aggregate measurements, build and parity checks. The fresh ARM64 job used Flutter 3.50.3, Dart 3.14.3, Xcode 27.2 and simulator SDK 27.2. The storage shell passed checks for 45 package identities, 51 local files, Darwin 0.4.3 and storage pod 10.0.0. Compilation took 98.95 seconds. No launch means no evidence of cold Keychain erasure, verifier calls, preserved settings or workout, re-entry or logout. The shell omits full app assets, other plugins, release signing, push and Apple sign-in entitlements and physical upgrade history.

The [control](control.md) reproduces a local decoding bug. The cause of the [older CPU failure](../health-dec16/result.md) remains unknown. The [older isolated run](../isolated-dec16/result.md) confirmed its own cleanup. Earlier U3 disposal remains unconfirmed. Do not contact earlier hosts or devices.

Only the isolated [driver](../isolated-dec16/fixture/device.py) and [tests](../isolated-dec16/fixture/test_device.py) changed execution. The driver checks both aggregate lines, compares second-interval integer hundredths against 4000 and emits fixed failure categories. Unexpected formats fail closed. The 58 [offline cases](offline.json) include the two local samples, all 4903 generated intervals and rejection before device creation. [Plan review](plan-review.json) · [Candidate and rollback review](candidate-review.md) · [Local publication review](local-review.md) · [Commands and exclusions](commands.md) · [Recovery](../../recovery.md)

[Candidate qualification](qualification.json) still failed after 76 G0 refusals and 11 checker cases passed. Strict G1 and the G3 analyzer fail. Keep Firebase Admin 7.8.0 with HTTPX 0.28.1 for engineering. Independent integrated acceptance and 13 requirements remain open, including signed archive, physical cohorts, identity, real test providers, G5 representative recovery against approved objectives, G7 advisories, backout, operational checklist, matched staging load and auxiliary qualification or supported exclusion. No PR, waiver, merge, deployment or release.
