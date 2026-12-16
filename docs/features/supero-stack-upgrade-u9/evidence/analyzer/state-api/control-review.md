# Independent G3 baseline review

Session `/root/g3_control` reviewed `8a0d66601ff5c1d5c17fb539a887d62bd8e98d6f`. Control approved. No control findings. G3 fails with 231 infos and exit 1. This decision covers only the baseline.

- Git ancestry and Flutter and third_party identity with c54d9ce4 confirmed. All 626 projected hashes matched, including eight synthetic files. The other 618 matched Git blobs, including all 30 original test files.
- Flutter 3.50.3 at 493b58a7, Dart 3.14.3, executable digests and offline runner matched. Enforced resolution exited 0. Setup rewrote options to 566e0049, then the driver restored tracked 8d5495be. Options, lock 23ed1549 and manifest 50a2857a matched Git immediately before and after analysis and tests.
- The reviewer parsed every diagnostic and checked coordinates, severity, rule and message. Raw analyzer output matched the archived candidate byte for byte. All 32 private return findings target createState().
- Machine events showed 27 suites, 27 successful hidden loader events, 61 distinct visible passes, no skips or failures and successful termination. Identities matched the archived candidate events and 3bef523e.

Correctness 30/30, contracts 25/25, failure handling 20/20, testability 15/15, scope 10/10. Score 100/100. No deductions. Read-only Git, SHA-256 and Python archive and event comparisons. No independent Flutter rerun, network, candidate validation or native, provider, database or operational qualification.

```text
5bb14b9f362f840d4ab72ba4b0ac49ead852af0c3ced27058c19aacfdc8a88ad receipt.json
95cfc382966f1be7baf31cad7fa0861a5a1e6aaa07097bc06327c35bca47e8ad occurrences.json
562528177fcf29b23b1f7030eabda5a1fd2ff6df3e8a78ac4a949c04c0e6e7e9 logs/analyze
734fba3651afe16e6cf57d127cd33d85a0f70264433beadc81835dc73ffee8a3 logs/tests
1464b6d54d348f194ffe2232fecf1f44e9cb091c776092cd19832ffc639b0094 measure.py
90334a26ad86a1a4df4e1e0d1d57a20b43a5653a8f6ab3e353a09a3656208b3e transitives/local.tar.gz
d31306aa3ef3e93a9d8e9f3088b20a7f82c88eb2597b6b92b16fdfaba916c03f projection-hashes.json
1ccb3bc08e087eddefe402e33be6172eb73d3f0efae3ced432df13841cb0754a synthetic-inputs.json
384072bf40125cc4c0cd64f6358ec88842e01a717935bb4cc8dff4632e0edba7 sorted identities with terminal LF
```
