# U7 focused test review

**Passed.** Independent session `/root/focused_review` evaluated the phase 8 prompt for issue #12 and task `supero-stack-upgrade-u7`. No unresolved findings or additional coverage requirements within the U7 development scope. The phase prescribes no numeric score.

## Revision and evidence

The final revision is `7217b1fa30b0d99b9b7366b3b21b614b8085c1b4`, tree `fb1c2fd63349735362f42d150c1f4545ca2a3bb4`. Its sole change from the initial review target `12bcec1f22708e92cf9d1a965ea6a606c4d8c05e` adds the focused results to result.md. The reviewed backend, Compose, Nginx, pgAdmin and scripts files match the exercised implementation at `7b40fe3efc1ee29ba4d79599ffea4f1b71bfbf0e`. I checked all 14 file digests in the G0 manifest.

| Input | SHA256 |
| --- | --- |
| Specification | 926d1058ab4b4994b30c8f801c8b99bf88820a35af6f5707b11b3fc7dd5d5722 |
| Plan | ed75862b91261983d73beb974bcd9bbc39fd205def19c728d8a008c77c963073 |
| Final result.md | e2ced014fbaa11e36515e510719226b895fa8d1a9d8033e3d39c80613a13a8a3 |
| G0 source manifest | bc83351d9626dc44abd9657e3b60fa8670d57abfa35f7f1a87c3798115229e9f |
| Corrected runtime evidence | 529a54f7a355c56c2d199ac2cda13d06e0441d00d60a2f9a0ca87500373f22e8 |
| Phase 8 full-suite transcript | e8f0f7045fcb7e107947bc81f601f714c934156aacf81ef57a06e19259c112fd |

## Direct checks

- `python3 scripts/u6_rehearsal.py negative` passed 58 U0 and six U6 preconnection refusal cases.
- `scripts/test_backend.sh -q app/tests/test_u0_safety.py` passed seven tests with one deprecation warning in the newly generated local PG19 fixture `u7-bc5e5c3fbff9`. I also verified the phase 8 full-suite transcript reporting 51 passed with 20 warnings.
- I exercised the actual HTTP admission context manager with a fresh temporary lock and marker. Cancelling a waiting coroutine left the lock available. An admitted coroutine held a shared lock while active and released it on cancellation. This local file-lock check supplements the container and client-visible tests below.

## Entry points and state changes

I matched the full original independent dev and prod result objects and the two observations file hashes against the retained evidence. The dev raw result SHA256 is `8877f36b8679324bfd87bec9fe6c02158b381ddb5d9ac5172c2520dda3ee2e80` and the prod raw result SHA256 is `5a16ce7df37cc77283d3f544e49e55de948e9efbccabc8b7bed693c98b7ab443`. [Overlay receipts](evidence/independent-runtime-7b40fe3e.json)

- The drain test holds the actual video row, observes a waiting API update, closes admission through a normal Compose restart and releases the row after at least twelve seconds. Both overlays returned the expected eight bytes twice with HTTP 206. The committed view counter increased by two and the replacement postmaster start time differed. The log sequences show clean shutdown after drain. During a separately sustained closure, both clients received 503 at about 50 seconds, recorded zero view changes and confirmed the lock could be acquired exclusively. The middleware checks admission before constructing its database session.
- The tests compare upload bytes before and after replacing the backend at a new address. They reject oversized requests without adding a row and preserve the resized image. They exercise the actual pgAdmin browser login, registration, connection and database lookup again after replacement. All nine startup and worker negatives returned a refusal on both overlays, including missing/mismatched TLS, incorrect database admission and a writable pgAdmin store with no active administrator. The exercised probes scan captured component and proxy logs for the synthetic authentication, request and private-key markers.
- I checked the corresponding U6 native restore and rollback receipts, hashes `ec4734b8c3b92b00801c309aeedad34e9ad4af82938120942419d8d9bd426791` and `cd44b7944f79aab3178c7a2a22b0f17f0735055de69a80e356b66ca1d33e1e3a`. Both record admitted app reads and writes on each overlay, the required failed restore admissions, an offline source and zero unreconciled rows. [U6 replay](u6-regression-review.md)

This focused session reused the independent Linux ARM64 stack and recovery runs for unchanged product bytes. The measurements qualify ordinary bounded Compose stops and the synthetic data exercised here. Operational CPU and storage, real traffic and recovery objectives, hard failures, ELK ingestion, mobile and external providers remain outside the checks. Issue #14 retains operational G5.
