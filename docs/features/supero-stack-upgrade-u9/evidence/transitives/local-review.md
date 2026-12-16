# Caller review and corrected rollover control

Independent session `/root/transitive_callers` checked control `1ac8f7484a71af735524fc816364a077aae00c04`, candidate `c54d9ce46977b4030ebd159972d1765a2027b199` and fixtures `ff19c491c98f0211c25d8c00d0ef2b4aba0bdcee`. The Flutter tree for the candidate and both test revisions is `1f46c83bea00f71b916440069a1983132beaa486`. **Initial scoped PASS, 99/100.**

1. **Open release gates.** Default analyzer exit 1 on both graphs. All 231 file, position, severity, code and message tuples matched. This local review cannot establish native, signed-device, provider, operational or U9 readiness.
2. **Medium coverage gap resolved.** A distinct [plugin suite](plugins.tar.gz) was missing from the first archive. The author compared nine fixture sources and the runner against the [historical 23-member archive](../mobile-dec12/behavior.tar.gz), then ran `bash behavior/run.sh behavior/<arm>` on two new enforced projections. All 18 identities passed with no skips or stderr. They include Darwin picker handles, camera permission, editor, cache, sharing and banner behavior. The reviewer verified all 626 projected inputs in each arm.
3. **Low, −1, resolved on re-review.** The first RFC 850 test mirrored the parser's century arithmetic. In `5a9698ae031269542281d0b2b7eccb56b37bf7e3` the fixture instead expects the current year plus 50 or minus 49 directly. The same reviewer matched both projected fixture copies and locks against Git and reparsed the [new machine results](rollover.json). All five candidate cases passed. The control passed four and retained the expected 1976 versus 2076 failure. **Re-review PASS, 100/100, no deductions or remaining local finding.** These five results replace the earlier five in the totals. Future clock simulation was not performed.
4. **Caller behavior.** The actual FeedCard menu callback shared two ordered files, preserved bytes and ignored stale-session and disposed-view completions. The synthetic iOS host exercised cancellation, sign-in, account isolation and sign-out. The deliberate public rename exited 254 for the missing weight_goal argument. Tracked lint, lock and manifest hashes matched at each measurement.

| Group | Candidate executions passed |
|---|---:|
| Existing tests including the original 61 identities in 27 suites | 422 |
| Path and banner | 4 |
| Public compatibility | 78 |
| Public routes | 90 |
| Overlapping writes and pagination, 25 commands | 33 |
| Parser, identity and UUID | 5 |
| Cached photo sharing | 3 |
| Separate plugin replay | 18 |
| Total including overlapping cohorts | 653 |

The reviewer verified all 297 [local members](local-members.json) and 26 [plugin members](plugins-members.json) as unique regular relative paths matching the scratch records. Raw traces retain local PJ paths and synthetic account markers. No credential or private key evidence was found. The reviewer used Git rev-parse, diff and show, SHA-256, jq, rg, tar and read-only Python comparisons. No independent Flutter, live database, Docker, provider or hosted execution. Publication requires separate review.

| Record | SHA-256 |
|---|---|
| Local archive | `90334a26ad86a1a4df4e1e0d1d57a20b43a5653a8f6ab3e353a09a3656208b3e` |
| Local member list | `94c96e5d6b3652448500426bf5e7664c3599fc8d4b6a2318a20b9101ad417ec0` |
| Plugin archive | `6a7f999b38a2f41d1146109b4dec6cf84ed119264975ab5a8a0ce7b248d00d5d` |
| Plugin member list | `5eddc4769640272af47448a5e5aa7bc8329a6bfd4a9ff206d8c22a606f982f8f` |
| Revised boundary fixture | `cddaf657e9d0d2c56885e9c49339725803d38b1f7b592ceb3f7a4d4d2532a318` |
| Revised result | `b6440bab6e38fc02e0503d91e7e67c04042754114f0a63d9275a0e169a154c30` |
| Candidate machine output | `c0e034cdaa289a28c9e14ecf53bac40713df09a658330bd38b1f93dd9f80290c` |
| Control machine output | `dda8465242882804a764bcfe32ffc7c7225be8b7d4005355e081a35b1d260974` |
