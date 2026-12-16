# Independent review of hosted attempts and simulator setup

Session /root/clear_native reviewed 4aa9706f5938ba0f7dee7af091164591c3ce8889 against 13cf69c828e6764ba9d7c60ec8072013ff1de45c. PASS for scoped CI, 100/100. No findings, deductions or scoped blockers.

- Integrity 30/30. Seven Git blobs, nine archive members, six job logs and 24 downloaded file hashes matched. Both iOS receipts bind 201a4ebb, 26 registrations, iOS 15 and unchanged locks.
- Behavior 30/30. Android release and both upgrade cohorts passed. Both iOS attempts passed 74 tests and native builds, timed out before launch at install, and deleted their simulators. The first also timed out at shutdown. Neither measured Keychain behavior.
- Safety 30/30. The 420-second timeout applies only to installation. Receipt deadlines remain 90 seconds. UUID ownership, storage assertions, nested deletion, 75-minute job and qualification checks remain. Eight driver doubles cover installation timeout and cleanup.
- Limits 10/10. Prior failures are retained separately. The new setup requires hosted execution. Physical G4 and overall qualification remain withheld.

Verified SHA-256 manifest 47c2e7bd218373cadcf115f2489bf50d4938c7412e7133b978fb2fb77272901c, simulator.py 92bb8f685c17d1cf58159f1846b48c572d13ac28279a391931647db6fd42df77 and hosted.tar.gz 5f91488a08233f4967718aed7fc0e43d9698bff7b9535574c0d04922fe8dcc41. Read-only source, log and artifact review without rerunning the simulator, Flutter, CI or providers.
