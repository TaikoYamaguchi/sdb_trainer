# Independent worker and recovery review

Session /root/builder_workers examined a82a2032b7c375d4942ae662952325fd5dfed78a against 755fb9da1e966a88f8ee4306fb28c1f0a74aca9a. Scoped PASS. Score: 100/100 (binding 25, delivery 30, restart 25, recovery and limits 20). No scoped defects or deductions.

The profile selection error and failed legacy Nginx 404 check remain recorded. The actual response code and cause are unknown. The review excludes joined services, load, remote publication and release approval.

The reviewer matched all 230 members with Git manifests and scratch, including ten live identities, contexts, product revision, freeze, successful outcomes and teardown. The U5 matrix showed 33 intents, 73 slots, 73 requests and 37 acceptances. Samples 294.165499 ms apart matched. All 66 duplicates and 33 terminal redeliveries had one acknowledgement each. The reviewer verified retry timing, exhaustion, three pre-effect gaps and the 12-intent basic matrix.

The dev and prod fixtures sampled five and six HTTP 200 responses during restarts. Each post-readiness read committed one view. Both timeout responses were 503 without writes. Recovery inputs match the old archive digest and nine-layer manifest. The reverse diff restored original Git bytes. Redis replay retained the original task ID.

| Artifact | SHA-256 |
| --- | --- |
| workers.tar.gz | 164af5613b764f583027b1197289aed030e488df7639332d4d95a00f26601511 |
| drivers.tar.gz | 00646024716bd7810c889b6dad42685b131ef0f5bbcbfa70fdfe09a4c1acd346 |
| workers.md | 9ed0f347f20ebfce007d3f7c9828a0cae291b9930ad9944b3e20d5f7361e26cd |
| commands.md | 6261056b668e3ea8a733a54d5f98d4d61eabdf3846243f8c5dfed44d113b942c |
| recovery.md | 64663b9369a27f501b81e2fe588e05cfce32052940e1ae928a76df16ecf635bb |

Read-only Git, archive and scratch review. No application, DB, Docker, provider, device or hosted rerun.
