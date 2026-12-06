# Independent returning Kakao session fixture review

**Verdict.** The single authored widget test passed on commit `52656cef94607db3ada629ba80b375451135558d` with exit status 0. The run exercised the returning-account path through the production Kakao button callback using synthetic credentials. No functional defect surfaced within that scope.

| Evidence | SHA-256 or reference |
| --- | --- |
| Independent session | `/root/u4_environment_review` |
| Git Flutter tree | `36bc94edc84a8e19b6867047b81ba0bfc88e14dd` |
| Copied fixture, identical to authored file | `86db011d5c46be3080a68bd4b9f3c490a183235f1e39d6d78d74c8b637ca81df` |
| Raw output, kakao.log | `2f0c745fca6aff8fdeea97a436f82d56c2c707dba7d5a8058533cb12d6e34ab9` |
| Original pre-command synthetic projection | `5016986e19ec74d3d7e2025aa5adfd86b8e2cdf808c19a44f7651fc3b8e55ace` |
| Exact product code and shared test fixtures | kakao-app-sources.txt records SHA-256 and Git blob IDs for eight files, byte-compared with the target commit |
| Approved spec / plan SHA-256 | `30d1d787fb599d9c0eb148aa71e0d9a0a973485e4c266717437e3b0689a51273` / `cae0db9e638308449b5930f53dc82d2f6d3ac9b5e3085a3b3fb6402505f9bcfb` |

**Observed sequence.** The fake SDK token manager supplies a preset synthetic returning token. The production callback runs twice before acceptance. While the response is pending, the SDK recorder has only one GET for `/v1/user/access_token_info`. The application HTTP recorder is empty and the storage map has no active account record. After acceptance the only next SDK request is GET `/v2/user/me`. The fake supplies the synthetic account email. The application recorder then accepts one POST and one authenticated PATCH to `/api/user/prior@example.invalid`. The application writes one generation-1 active account record, saves the expected token and email and retains the previous theme and exercise values. The account provider, body state and analytics ID update. The test consumer switches from LoginPage to its protected placeholder.

**Isolation and limits.** The fixture supplies the Kakao key, platform provider, token manager, SDK HTTP factories, synthetic token and profile, mocked Firebase Core/Analytics, preferences and an in-memory iOS storage method channel. The application client is an in-memory MockClient restricted to 127.0.0.1. A macOS sandbox also restricts outbound IP connections to loopback. No live account or provider participated. The test invokes the actual button callback directly and observes a fixture-defined protected screen. First-time KakaoTalk authorization, account chooser, cancellation, invalid/expired-token recovery, physical touch and native persistence remain unverified. The token manager's read count is unasserted. The POST assertion checks method and order only. Static inspection of user_repository.dart identifies its route as /api/tokenkakao/{email}. The PATCH assertion checks the path and bearer value. This run adds fixture evidence only.

**Commands.** These commands ran from /Users/chanwook.lee/PJ/scratch/u4-apple-recheck.x9KiAs, reusing the approved sanitized projection and its offline dependency resolution. The run launched a fresh Flutter test process. The allowlist and sandbox are in loopback.sb, and run.sh invokes Flutter 3.50.2 with an isolated HOME and telemetry disabled.

```sh
cp /Users/chanwook.lee/PJ/scratch/u4-social-fixture.gES9dd/flutter/test/kakao_handoff_test.dart work/flutter/test/kakao_handoff_test.dart
cmp /Users/chanwook.lee/PJ/scratch/u4-social-fixture.gES9dd/flutter/test/kakao_handoff_test.dart work/flutter/test/kakao_handoff_test.dart
/usr/bin/sandbox-exec -f loopback.sb /bin/sh run.sh test --no-pub --reporter expanded test/kakao_handoff_test.dart > kakao.log 2>&1
```
