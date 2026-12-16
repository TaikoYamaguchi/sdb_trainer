# First candidate review

Independent reviewer /root/runtime_product, control 4fa31a824d049307d304b7ce2183d8f7a8145516, product c6eb9534cdc6097f74bbdb95bc3c33f233697afb, freeze 3bf74a5c065651f9f8e8a7f41239086141acb612. BLOCKED.

1. High. The U5 overlay calls kill directly at lines 110 and 115. The archive lacks kill, ps and pgrep. The first call exited 127. Restore procps, check executable availability and rerun unchanged. Error 9af311e04a5bcec282aa1775620737ad6a3fc894e105b91bc2a63630af2944e0, successful teardown 13d04049057a346d71909fd0357f593a3659d5a56ae5f20b3d72a90a93cd1921.
2. Medium. One of 138 native paths failed to load. _tkinter needs Tcl and Tk. Pillow also lost RAQM, FriBidi and HarfBuzz. No direct caller found. Five codec hashes matched. Restore these capabilities before reporting parity.
3. Low. Check kill, readlink, tr, grep, touch, test, sh and cat directly alongside tool versions.

The eight product files matched dd43f28f9e60be8a3d67de7739c932966e006d12de21d03887caa13ded07e4c8. All 18 Debian pins and 32 downloads, both slim manifests, 103 runtime pins with 121 hashes and three build pins matched. Recomputed 12 and nine layer hashes and DiffIDs and checked 104 METADATA, WHEEL and RECORD hashes. Changes to 78 RECORDs covered 77 REQUESTED markers and psycopg2 only. No other native site-package change. ABI, libpq, CA count, zones and tested CLI versions matched.

Score 89/100. Packaging 26/30 for missing commands, guards 25/25 for substitution coverage, ABI/callers 20/25 for lost capabilities, evidence 18/20 for the preflight gap. Read-only Git, Python, shell, archive and log checks. No live tests, Docker, DB, network or scanner rerun. No qualification or publication verdict.

| Artifact | SHA-256 |
| --- | --- |
| Scan bindings | 07e1f70b5846473c9b9943f69ef784f3709249c41b423a5d5fd6d776e36a747d |
| Archive | f52122d591754b0981172a40cc2129c4f7190bb5a4fca1738cf149549945f9f3 |
| Inventory | db7cae75f789a94a460c5f333308f9cf2960294102781ca45a03e6fd9523f85a |
| Control native | 1b32b07734e331453e024005c9447b4f5e03267703f4af9d6680b34070040490 |
| Candidate native | b4c25b0b4bf4f603428e43eb0d996e1804df232266055b2a1807bc02f081de6e |
