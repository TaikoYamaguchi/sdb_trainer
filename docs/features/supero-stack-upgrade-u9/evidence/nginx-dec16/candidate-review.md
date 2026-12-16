# Independent candidate and focused tests

Session /root/nginx_candidate reviewed 7494d8d1115cc61dd9e1cae330139cc8a3eebbe8 → 46de6e6f5d053f59cd24d7d8dd3d08d7bae11988 plus test-only 11ce2144599bae7b4d7dfe2c1b0375333508e057. PASS for this scope, no findings, deductions or blockers. Score 100/100 with correctness 30, contracts 25, failure handling 20, tests 15 and scope 10.

All supplied hashes matched. SHA-256 for the six script hashes and paths sorted by path in scripts.sha256 is 88b739a3eb11b7d01f02332daeed700de815d21cf4fa4bba5a1b73547c56e3ee. The [reviewed plan](plan.md) is 26df4d9aa479330dc331effa8c47a1aa9f299ab5838f594b106f07cd28bcc987.

The three paths and query strings, historical/current selection, event counts, identities, searches and rollback assertions remain intact. Listener checks use only /proc/net/tcp in the verified owned container. Recursive volume verification and the sole transfer share the 25-second monotonic deadline. Curl disables configuration and proxy use, discards the body and accepts only exit 0 with HTTP 404.

The reviewer traced failure records through U8 and U9 teardown and checked unchanged generic HTTP behavior. Both `git diff 7494d8d1..11ce2144 --check` and an independent `TMPDIR="$W/tmp" python3 -B scripts/tests/test_u8_nginx.py -v` passed. All nine cases ran. The author log hash is 9e7f1b8733839baa29a41957093395ec847ef091bb95347f95b5a4aa4ac308a0.

The delayed barrier d1fbe999acbdec3e001260c517fdcf73fd06007596d74cca37db6aa50839fc6b releases after the first observed miss. Receipt d20dca17703bfe2afd57fb25cb4d6589d2c018d18d6d61f88b36d14967b85cf2 records two probes, one curl, exit 0, HTTP 404 and one access line. Empty inventory c7b85fb814fec59d006afcef7cf20ceb1c62e10d2a05bf91d7efe1ce98ba1c5f followed.

No live Docker, DB, application, network, CI or field execution in this review. Joined replay, rollback evidence and remote publication require separate reviews. Historical cause remains unknown. Qualification remains withheld.
