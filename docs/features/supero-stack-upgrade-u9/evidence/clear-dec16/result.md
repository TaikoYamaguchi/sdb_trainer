# Interrupted iOS account erasure

**The Dart regression is corrected on [201a4ebb](https://github.com/TaikoYamaguchi/sdb_trainer/commit/201a4ebb11976b3f8fdeb006b0b0e30eeff1ea74). Physical G4 and U9 remain blocked.** [Control review](control-review.md) · [Plan](plan.md) · [Step 5](plan-review.json) · [Candidate review](candidate-review.md) · [Commands](commands.md)

The pre-change [control](control.tar.gz) ([hashes](control-members.json)) used Flutter 3.50.3, Dart 3.14.3 and the actual Dart storage operation with a generated iOS method channel. A clean process for each case reconstructed the stored revoked marker and only the fields still present at interruption. The table reports raw presence, independent of whether a login screen is visible.

| Interruption after marker commit | After old controller retry | After old cold restore | After repaired retry and cold restore |
| --- | --- | --- | --- |
| Reply lost | Both | Both | Neither |
| Email delete throws | Both | Both | Neither |
| Token delete throws | Token | Token | Neither |
| Email delete silently ignored | Email | Email | Neither |
| Token delete silently ignored | Token | Token | Neither |

The previous retry accepted generation 2 and issued zero further deletes. Restore returned null, called no verifier and allowed a new login. Direct reads in the history, comment and user repositories could still observe the old data. The [candidate archive](candidate.tar.gz) ([hashes](candidate-members.json)) contains faults.json, test events and fresh-process probes. On recovery each remaining key was deleted once. Verification was never called. Theme, exercise list and timer survived. Generation remained 2.

## What the application does

On iOS, account_session.dart confirms a newly written revocation before erasing either key. A later inspection of a revoked record retries the remaining deletions, checks ownership before each delete and confirms absence and the marker afterward. No work escapes the serialized platform operation. An ignored write cannot authorize initial deletion. Persistent storage failure still throws. The LoginPage test observed the signed-out state and retry action through a second failure until cleanup succeeded. A separate expiry case covered legacy verification, active restoration and a rejected profile.

The only observed writer uses AccountSessions.platform. The queue orders cleanup with a subsequent login and orders a read during activation behind the active marker write. An old retry rejected a later accepted generation. Marker changes detected before, between and after deletes stopped recovery. This relies on one writing isolate. A second independent engine or process would require a shared native transaction. A crash before committing revocation can still leave the preceding account on disk. Existing direct key readers could still see residual data during a persistent storage failure. There is no guarantee of physical erasure while storage is unavailable. Android uses its original native operations. Public interfaces, key names, options and other platform semantics are unchanged.

## Local results and limits

All 61 original identities and 13 additions passed without skips. Five separate Flutter processes recovered the baseline interruption shapes. Another 15 mobile supplements and 13 earlier regression cases passed, including the loopback lost-reply upload. Both default analyses exited 1 with byte-identical normalized lists of 194 infos. The tracked lint file was restored after SDK setup in each projection. No diagnostic was suppressed.

[Hosted U9 qualification](https://github.com/TaikoYamaguchi/sdb_trainer/actions/runs/49746305034/job/153246664061) exited 1. All 18 gate lines matched the local run. Preserve the compatible Firebase Admin 7.8.0 and HTTPX 0.28.1 engineering pair, strict G1 failure, G3 contract conflicts and all 13 blocked groups. The historical qualification matrix was left intact. Reopening requires independent review of the exact integrated candidate and the [field and operational evidence](../../recovery.md).

## Native boundary

[Hosted Android and iOS results](hosted.md) include the two initial failed attempts and the separately reviewed simulator driver correction. Android release and both emulator updates passed. All three iOS jobs passed the ordinary tests and main native builds but failed before the real storage check. The last simulator did not confirm deletion. No native Keychain pass or release qualification is recorded.
