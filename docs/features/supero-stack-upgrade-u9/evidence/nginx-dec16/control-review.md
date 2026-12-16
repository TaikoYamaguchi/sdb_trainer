# Independent G6 control review

Session /root/nginx_control examined baseline 7494d8d1115cc61dd9e1cae330139cc8a3eebbe8 and evidence 04fa25981874afca1ea72ec694e8959f6b19fb5d. PASS for the control only. Score 100/100, integrity 30, behavior 30, safety 30, limits 10. No control defects, deductions or blockers.

**High, baseline behavior.** u8_fixture.py:271 returns after Docker start. Legacy, target and admission call unchecked HTTP immediately at u8_rehearsal.py:81, u8_target.py:171 and u8_compose.py:146. u8_stack.py:221 discards transport exit. This permits both early connection failure and acceptance of a 404 with a failed transfer.

The historical cause is unknown. All 25 driver hashes and eight scratch trial files matched. The legacy assertion failed before candidate startup. No status or transport evidence survives. All ten control members matched scratch. The projected U8/U9 sources and Nginx files match baseline. Only the scratch entrypoint was held. Project supero_u8_e9e522c6aa33b669 recorded one curl, exit 7, HTTP 000, zero access lines and a listener after release. Separate logs supersede the retained mixed transcript for interpretation.

| SHA-256 | Artifact |
| --- | --- |
| 00646024716bd7810c889b6dad42685b131ef0f5bbcbfa70fdfe09a4c1acd346 | builder-dec16/drivers.tar.gz |
| 4dc508ea79ddd9f873aa46fc48684bd458c92fd850a7fdd3fc817b6ae79e423e | nginx-trial/receipt.json |
| 3cff47be76ecf865e75b59495882426327ee4e1284aba23cace7f03d44052132 | control.tar.gz |
| 6e1265f57b20199835780f49c088666e1b769379a1d4df87e4bc8fdd47ce6019 | control.log |
| 2682bda894370d2766e7059706344d7eea55f004b151d6ddc82a9742e72c9c17 | control-driver.log |
| 62fae80efa0f6ea8642429b4c77c398e2a7329ea610fb60d07cae8803eaebc06 | control-negatives.json |

G0 binds 76 checks, zero parent socket/Docker attempts and zero reported child effect counters. The driver verifies private colima-u8, ARM64, available disk, ownership and empty engine before and after. Shutdown recorded.

Read-only Git, source, projection and artifact comparison. No services, network or DB rerun. The forced delay establishes possibility only. Candidate, full joined replay, qualification and field gates remain unverified by this review.
