# G6 Nginx rehearsal on December 16

The legacy fixture could attempt its only request before Nginx opened port 80. The old unchecked HTTP helper also returned a status without the transport exit. A 404 from a partial transfer could therefore pass. The original [builder trial](../builder-dec16/integration.md) stopped at the legacy assertion without recording either value. Its cause remains unknown.

The [independent control](control-review.md) verified both the archived failure and the forced delay. In the clean control transcript, one curl returned exit 7 and status 000 with zero access lines. A listener appeared once the barrier opened. In the candidate fixture, the barrier opened after one observed miss. The second read found the listener. One curl completed with exit 0, status 404 and one access line.

## What changed

Revision 46de6e6f5d053f59cd24d7d8dd3d08d7bae11988 changes scripts/u8_fixture.py, u8_stack.py, u8_rehearsal.py, u8_target.py and u8_compose.py. The new operation reads Linux /proc/net/tcp inside the verified container. It checks for the synthetic wildcard IPv4 port 80 in LISTEN. That observation permits one request. The 25-second deadline includes readiness, nested ownership checks and transport. A listener alone cannot satisfy the HTTP or downstream assertions.

The ELK receipt records each stage and phase, probe count, status, transport exit and elapsed milliseconds. Missing observations stay null. Response bodies and stderr are excluded. An injected exit 18 with HTTP 404 followed by a cleanup failure persisted in failed-transfer/receipt.json and blocked the joined step. The original Elasticsearch and Kibana HTTP helper is unchanged.

Revision 11ce2144599bae7b4d7dfe2c1b0375333508e057 adds scripts/tests/test_u8_nginx.py. All nine focused cases passed independently. Six freeze and eleven gate tests passed locally. Both guarded projections recorded 76 controls and zero parent socket or Docker attempts. The [candidate review](candidate-review.md), [commands and exclusions](commands.md), [candidate archive](candidate.tar.gz), [member hashes](candidate-members.json) and [backout](../../recovery.md#december-16-rehearsal-backout) give the exact inputs and verification scope.

## Joined ARM64 run

The private profile had 59,385,272 KiB available. The host had 41 GiB available. Project supero_u8_5efd5b36954bcd93 traversed 8.14.3, 8.19.26 and 9.5.7. Each stage below saw a listener on its first read, issued one request and stopped the writer. Times include writer startup and stop.

| Stage | HTTP | Transport exit | Elapsed ms | Visible documents |
| --- | --- | --- | --- | --- |
| Legacy | 404 | 0 | 544 | 4 |
| Target | 404 | 0 | 542 | 14 |
| After admission | 404 | 0 | 550 | 15 |

Between target and admission the 8.14.3 rollback restored the four baseline events and replayed up to 14. Repeated segment replay retained the same IDs, projected fields and times. The six admission refusals held. The final view gained exactly one /fixture/admitted event. Counts match the [preceding joined run](../builder-dec16/integration.md).

The ARM64 archive SHA-256 aac8a48486fc28e834e41168cd4218edfd5a16e0e9066d7cff8b2bb102a7e9b5 matched the published scan binding. Config bbb7a18c84413f5212aaba15e62a64ccb65ee9554886a3b25b3b8546ba298aad, nine layers and 104 installed distributions matched. Live API and worker both used manifest a8d2cc15c69724e54371a0f06356fb27b71ff04b8846e476f16c2ee84023c325. Startup took 3.732 of 120 seconds for PostgreSQL and 45.033 of 240 seconds for the full stack. Nine healthy, unprivileged services shared one internal network without published ports. The generated upload matched its stored row and readback. One correlated request appeared in Kibana. The recording receiver accepted one workout, one comment and one mention, matching the three intent destinations. No real push was sent.

The empty-engine checks found zero containers, zero volumes and only the default networks before the delayed test, after it and after the joined run. The VM stopped. The final receipt SHA-256 is 91d5abd24a28a7c53fee84fb75e210eb5d76e19d0ebf4fb58b10b92c06268b4d.

## Qualification withheld

Local qualification exited 1. The candidate changed and full independent qualification remains pending. The tested engineering pair remains Firebase Admin 7.8.0 with HTTPX 0.28.1. Strict G1 and G3 analyzer checks still fail. Thirteen blocked groups cover signing, physical upgrades, clear/logout/retry, identity, real test providers, representative recovery and load, advisories, operational backout and checklist, and auxiliary evidence or authorized exclusion. No release, waiver or PR is implied by the synthetic pass.
