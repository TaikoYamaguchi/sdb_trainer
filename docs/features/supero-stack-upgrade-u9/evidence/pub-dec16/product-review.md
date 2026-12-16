# Independent product and graph review

Session `/root/pub_product` reviewed product 2c1c59680050bef90c23f7c971d8cbdcefd2d8a5, tree 59e76e0afb8b1412915c781e428771f39dc7d83c. The six-file [manifest](product.sha256) has SHA-256 e595051438ca0164747b9cd1978ed4ba863069a7770d550f22b57e16824ab0c4. Scoped product and graph approved. No product defects.

1. Release blocked by G1 and G3 failures and thirteen blocked groups. Hosted and expanded review remain separate from this decision.
2. The exact patch 885fc166e9267930070f5910c1f386e7c66bc2fe39bd31361ec4b6fecbd0788d reversed to parent 2eecde4b5ca3bd953b80e11263af8804459f2544, tree d2a8997b92b472ae0dad20101c09a9152956a776. The remote matched the candidate and included master 4d8c1d06.
3. Re-fetched 34 archives and compared metadata, environment, dependencies, licenses and 1,709 source files to cache. Verified eight manifest and 17 lock changes in 239 packages, unchanged dependency edges, kinds, six registration sets and seven constraints. The three trial inputs matched. Both independent 233-query OSV batches returned matching hashes with zero hits. Confirmed native SDK declarations, floors, Pod checksums and CI bindings.
4. Checked three 626-input projections, hosted cache hashes, lint restoration after setup, all 194 identical diagnostics, 27 successful loaders and 61 original named passes without skips on each. The analyzer exited 1. Receipt hashes for control, inverse and candidate are recorded in [control review](control-review.md) and the [local index](local-members.json).

Correctness 30, contracts 25, failure handling 20, testability 15 and scope 10. Score 100/100 with no deductions. Read-only Git, YAML, event, registry, archive and OSV checks. No independent Flutter compilation, native launch, provider, database or field tests.
