# Isolated G4 control review

Session /root/isolated_control reviewed f150723a8d29a3d7baa2b284567c38a00dc2c20e and control.json SHA-256 ce922b83b48f624d9f9d00552e6b4611db1dba5fe4d059e308e6c576a34f1e37. No control defects. Native Keychain unobserved, job 153282036397 disposal unconfirmed and 153314438445 withheld qualification.

- Identity 30/30. Remote head, 16 Git and disk hashes, 18 hosted and replay members and four raw GitHub logs matched. Flutter, third-party and U3 workflow bytes match 201a4ebb.
- Observations 30/30. Three sets of 74 tests and main builds passed. Jobs 153246664188 and 153264265094 failed installation and confirmed deletion, the first after a shutdown timeout. The third failed readiness, shutdown and deletion. No seed or recovery ran.
- Isolation 25/25. Public repository and standard new xcode-27 VM policy verified. Leave the old resource untouched.
- Limits 15/15. Git, archives, logs, job and runner documentation review only. No app, simulator, device, provider, backend or CI execution.

PASS for control only, 100/100. No deductions. Separate plan and candidate reviews required.
