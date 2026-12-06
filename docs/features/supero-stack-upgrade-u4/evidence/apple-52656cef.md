# Independent Apple handoff fixture review

**Verdict.** One synthetic success-path widget test passed on product revision `52656cef94607db3ada629ba80b375451135558d`. No functional failure surfaced in the exercised path. Physical iOS sign-in, native storage and the full protected application route remain unverified. This checkpoint does not qualify a release gate.

| Reference | Value |
| --- | --- |
| Independent session | `/root/u4_environment_review` |
| Spec / plan SHA-256 | `30d1d787fb599d9c0eb148aa71e0d9a0a973485e4c266717437e3b0689a51273` / `cae0db9e638308449b5930f53dc82d2f6d3ac9b5e3085a3b3fb6402505f9bcfb` |
| Git root / Flutter tree | `5142f477bf8f305a27a2dad1642ebf9dc6fc7e7b` / `36bc94edc84a8e19b6867047b81ba0bfc88e14dd` |
| 619-file pre-command synthetic projection | `5016986e19ec74d3d7e2025aa5adfd86b8e2cdf808c19a44f7651fc3b8e55ace` |
| Copied authored test SHA-256 | `37b10b0e4d07ad4aa70062e44c1e25abd554a2190b5e0e2d91d21e07633f5e9f` |
| Raw test output SHA-256 | `37ae07ced64f21985b4800e59864f4ad8202f568cc3787fe86de5817b8549ab4` |

**Observed behavior.** The fixture displays the production LoginPage with Flutter's iOS target override. It locates the Apple asset's enclosing IconButton and invokes its callback twice before a synthetic selection resolves. It observes one pending Apple prompt, zero application HTTP requests and zero active records at that point. After selection, the recording Firebase interface accepts one Apple-provider credential. The HTTP fake accepts one POST after Firebase handoff and one PATCH for the synthetic account with the expected bearer token. The recording iOS storage method channel observes one active account write at generation 1. Assertions verify the synthetic email and token, retained exercise and theme keys, account provider state and analytics ID. LoginPage disappears and the observing widget displays its protected placeholder.

**Scope limits.** The callback is invoked directly, so gesture hit testing is outside the assertions. The mock checks the Firebase provider ID, while token and code contents and verification are outside its assertions. The POST path and body are unconstrained. HTTP is an in-memory MockClient restricted to 127.0.0.1, with a process-level nonloopback outbound IP restriction during dependency resolution and testing. Apple, Firebase and the iOS secure-storage channel are supplied by the fixture. The protected placeholder observes the real LoginPageProvider. Production navigation, Apple authorization UI, native Keychain persistence after process restart, token validity, provider failures and relogin are outside this single success-path test.

**Prior control comparison.** The Flutter diff from `922e44e55b8ca726964397aceb446148f0e116e1` has four changed paths, login.dart, routinetime.dart, login_success_test.dart and timer_handoff_test.dart. The earlier share implementation and dialog source are byte-identical. The earlier timer provider changed, including pending show retry and restore when a timer is running. Login now restores the workout timer asynchronously. The earlier timer and share executions remain attributed to their original commit. This review executed only the Apple fixture.

**Reproduction.** Use this scratch directory as the working directory. The constructor verifies each baseline file against the previous independent synthetic projection and each changed Dart file against the target Git blob. The pre-command manifest is byte-identical to the separate synthetic projection at u4-test.I5R8TH. The private pub cache was cloned from the previous independent fixture run. The Flutter 3.50.2 runner uses a stripped environment with a scratch HOME and telemetry disabled. Flutter's upgrade of the scratch analysis options during offline package resolution is visible in pub.log.

```sh
python3.15 -I project.py
cp /Users/chanwook.lee/PJ/scratch/u4-social-fixture.gES9dd/flutter/test/apple_handoff_test.dart work/flutter/test/apple_handoff_test.dart
cmp /Users/chanwook.lee/PJ/scratch/u4-social-fixture.gES9dd/flutter/test/apple_handoff_test.dart work/flutter/test/apple_handoff_test.dart
cmp projection-hashes.json /Users/chanwook.lee/PJ/scratch/u4-test.I5R8TH/projection-hashes.json
/usr/bin/sandbox-exec -f loopback.sb /bin/sh run.sh pub get --offline --enforce-lockfile > pub.log 2>&1
/usr/bin/sandbox-exec -f loopback.sb /bin/sh run.sh test --no-pub --reporter expanded test/apple_handoff_test.dart > apple.log 2>&1
git -C /Users/chanwook.lee/PJ/sdb_trainer-issue-9 diff --name-only 922e44e55b8ca726964397aceb446148f0e116e1 52656cef94607db3ada629ba80b375451135558d -- flutter
```
