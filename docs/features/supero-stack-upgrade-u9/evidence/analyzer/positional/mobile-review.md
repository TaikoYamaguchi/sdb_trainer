# Independent review of the U9 Flutter binding change

Reviewer session `/root/g3_candidate_review` reviewed product `67aed03d9afc34b1e449504b4297a0ba9aee8ece`, Flutter library tree `3f2422543fcdfc966eb0dfae9f68033e76e46974`, against control `5fa7244411fc08cb1e0d728246bd7d8ea3f0f3c1`. The reviewed evidence commit is `611fdcc12db3f81cc1e22e17a77220822364be1c`. The scoped product and evidence verdict is **approved, 100/100**. G3 analyzer and overall U9 qualification remain **blocked**.

## Findings

There are no unresolved findings on the changed product or reviewed local evidence. The pre-edit plan ledger identified two selected declarations by the index of a co-located lint. The corrected evidence maps the naming diagnostics to control indexes 42 and 55 and the type-name diagnostics to 41 and 54. Comparing the two ledgers confirmed these two index corrections are their entire difference. All 156 source coordinates and all 94 authorized substitutions are identical. No deduction remains on the corrected evidence.

## Verification

- Reconstructed all 15 changed Git blobs and corresponding projected files byte for byte using the 30 declarations and 64 approved references at UTF-16 positions. All other product inputs match the control. A second resolved-AST traversal found each candidate declaration and its references, identical enclosing function and variable types, no unexpected same-spelled token within the enclosing function, and no plain assignments to the renamed bindings. The exact delta preserves surrounding call arguments, named labels, member accesses, wire keys, logging text, callbacks and interpolation suffixes.
- Compared all 55 invocations of the selector spellings across the projected library and ordinary tests. Each retained its call site, available static target, receiver type, argument count and argument expression types. Every argument was positional. Twenty-eight receivers were dynamic. This inventory includes same-spelled calls to unrelated methods.
- In a fresh U3 projection under PJ, ran `flutter pub get --offline --enforce-lockfile` (exit 0), restored the analyzer options from the candidate Git blob, then ran `flutter analyze --no-pub` (exit 1) and `flutter test --no-pub --machine` (exit 0). The exact tracked options hash was `8d5495befc5cfbf19180cf122f6884f8337e2b26371c2445602df41fe547ed62` immediately before and after both commands. All 625 projection hashes matched. Matched all 264 surviving info tuples including messages and shifted locations. Thirty naming diagnostics and two co-located type-name diagnostics disappeared, with no new diagnostic.
- Independently executed all 61 ordinary identities, the 15 mobile supplemental cases including loopback multipart and the 13 focused cases. Each succeeded without skips. Checked the author’s raw logs and the published test names and outcomes. The test and analyzer processes used a scratch-local home, cache and temporary directory with loopback-only outbound networking.
- Replayed the three compatibility experiments in another synthetic projection. The identical BodyStat consumer ran against the original model and failed with the expected named-parameter error against the renamed model (exit 254). The forwarding import ran and its legacy filename retained FILE_NAMES. Directly declaring path_provider changed only its lock classification. The modified fixture produced exactly 262 infos after removing the two dependency findings.
- Matched the recorded local gate outputs and hashes and checked the candidate hosted gate’s job identity and step conclusions. The hosted preconnection step passed and qualification failed. The scoped score covers product-delta fidelity, local mobile behavior and evidence accuracy. Native release compile and emulator observations have separate review. Physical devices, signing, live test providers, representative operational recovery/load, runtime advisories, backend/image prerequisites and auxiliary contracts remain outside this session’s execution.

## Reviewed artifacts

| Artifact | SHA-256 |
| --- | --- |
| Corrected binding ledger | `459f8a42e58b33f0f3d84590e39546a9864d56107e3696bd98d6d69d6f18efbf` |
| Occurrence and caller comparison | `5ca9cb1fcf345aa009e92d0133d4fc357c8489de53536ccd2c60e403a2d3b76a` |
| Author verification receipt | `3bc1c023a229b611d63f864380e6db0b8dad5d231ab882cd4183addedca36e43` |
| Binding results | `c919c8362e90ee1a18000925d43fcadb179f4d66ee826f75a6f689fbc4770e0e` |
| U9 results | `5f0f5c9c29785a8ef9dd65c64f2c159e651328e60452894ba690142ebfa35de1` |

The independent scratch directory is `scratch/u9-binding-verify-590a80.gV4wm9e6` under PJ. Its `review-receipt.json` SHA-256 is `6a24bb130f09a692298c9dfe9fe03cfa29384c97253ff7a2901ccebd8a5c8998`. It binds the SDK, reviewer scripts and machine receipts, including the raw command stream hashes. The ordinary run receipt is `f22ef1b8a55b1f2b3ba347c9c6e5c09f43416aa7cfca4bdfa376f843d0bd700f`, the supplemental run receipt is `2a4cfd4ceb89c966189964008b7fa4e643afbbc0bb322c0000b08016abdda4f3`, and the compatibility receipt is `5a8da5b94d1e96b1a0df13dcad8b8c4ef19e5d62ab4f4d376718c18487019972`.
