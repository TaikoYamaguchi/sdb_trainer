**Scoped PASS, 98/100.** At revision `73a0abf2d3d24f0120ca623f70d2d523a9f4321c`, both historical applications seeded five records on isolated API 30 guests. After a process restart, the corrected reader matched all five values and verified that the preference files and prior certificate snapshots stayed unchanged. Both applications then completed their own cold restore. [Hosted run 47653540529](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47653540529)

| Historical storage | Seed / cold PID | Reader result | Signed prior APK SHA-256 |
|---|---|---|---|
| 9.2.2 | 2252 / 2320 | `CBC:5` | `9d7c69cdf6ea678db902c48c81ae4837fdeeb42315d4683251345b8f9ef8f100` |
| 10.0.0 | 2258 / 2319 | `GCM:5` | `01cd3d0f4726329a41a3b86bce2c4482916e5a4600e0a2784989fd1e27a3b684` |

I verified all five supplied source digests, including `PreferenceDisk.java` at `a560e09aa672923ce0b34883d156fe69e06bac9966fcb75a3c1f7d66dcc9f1a4` and `PriorStorage.java` at `ae58d806a7482cbc2d56557fcef641ca1f8d01b16b6c56b5063d80aeb2a654d4`. The runner’s package-lock and historical-input digests match independent projection. Both guests reported `Supero` and `high_importance_channel` at importance 5. [9.2.2 job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47653540529/job/146094708507) · [10.0.0 job](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/47653540529/job/146094708835)

**Findings.** Zero blockers for this five-record read-only comparison. Two low evidence limitations account for one point each. The runner retained zero APK artifacts for independent binary rehash, and the channel checks searched the global notification dump.

**Verification limits.** The two readable cohorts now require verified migrations. Recovery from interrupted or mixed stores, durable commit and retry, same-signer candidate updates, logout and release readiness remain open. Reviewer session `/root/prior_fixture_review`.
