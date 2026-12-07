# Independent review of the corrected mobile candidate

Reviewer session `/root/independent_g3_review` approved the scoped mobile source and evidence with **99/100**, finding no open P0, P1 or P2. The reviewer deducted one point for coverage breadth. Widget and API fixtures cover selected behavior. Physical-device and live-provider states need their own verification. The default analyzer still fails.

| Target | Immutable Git object |
| --- | --- |
| Product | `c9d43ad86ab872b4d5ca0bb048e6c5a442263d24` |
| Product tree | `5a985b48dc4704a936d71739aeaa9b4d8dc7cc85` |
| Flutter lib | `d5d339cb0d10b1bb60ebbf13e83eb91eab681aa4` |
| Evidence | `d4e227a8f5db08373d3bdb9bc8878206930b1ca0` |
| Evidence tree | `fbbbb82525b6a6a24bd1488a79271a8f6eb9112d` |

The reviewer verified all 20 raw batch lists, all 20 ordinary test identity sets and all 15,254 one-to-one links between adjacent diagnostic lists, including the 19 manually explained mappings. All 296 final diagnostics trace back to the original 2,500. The reviewer checked the submitted failing controls and successful replays, resolved declaration and reference data, client compile error, filename lint and dependency lock reclassification. [Earlier P1 finding](discard-review.md)

| Independent replay | Outcome | Reviewer raw SHA-256 |
| --- | --- | --- |
| Flutter offline enforced-lockfile resolution | Exit 0 | See the exact lock and SDK in the batch receipt |
| Flutter default analyze | Exit 1, 296 infos, zero warnings/errors | `ddc4dfd8b52afe3fd4ac7f6409dc71d344c1281aed4021a956bb61ff8114173d` |
| Ordinary Flutter suite | 61 passed, zero skips | `8fe11d796b2a4f82a7f6e8920e6c67612cbe3f3515c3431f35c02b7f066adb9a` |
| Existing mobile supplements | 15 passed, zero skips | `2e97ed6f9c29ab8192cb3c87b1aabd13d6b1d8cebc73a011fc86509b526bbf44` (sorted raw hash manifest) |
| Frozen focused fixtures | 13 passed, zero skips | `529cadca204d82aee50651ebce0d9076c78bce82c032980896956728511c283e` |
| Independent detached discard | Zero workout and filter writes, replacement retained | `60006c7c1d9714e24131cdf24103768de6bea91e3b4f72146e501e8b6beae51a` |
| Independent attached discard | Confirm wrote once to each provider and popped. Barrier dismissal made zero writes and kept the editor. | `7314ad33f845ed51f207b32fc4c373795d8d50ea36863953fda88ca5f58714d8` |

The reviewer independently ran both G0 refusal programs and the eleven checker tests successfully. The qualification command returned 1. The P1 is resolved on the corrected product. G3 overall, the strict resolver, signed device/provider evidence, representative G5/G7, advisory dispositions and auxiliary qualification remain open. Its separate hosted native review covers compilation and emulator observations.

## Verified evidence bytes

| Artifact | SHA-256 |
| --- | --- |
| batch-receipts.json.gz | `81f6a289fff71fb532a897f0b584a9397c2345ee31b2174afe7089665d551a1e` |
| contract-checks.json | `7f634f0f09e0cd28b827cd5ffc9d2b6994d4cd09a6ae7b305c64d52d997c7a6f` |
| diagnostic-occurrences.json.gz | `974ea3d240de3a86c5ecbb3fa1641ad693340d4be298204e6a0b9dbf39845d0f` |
| discard-review.md | `b5bb20caf9777aaf817cd3dae82d7fb6a12b826f587a62a834526ced96c24acc` |
| mobile-replay.json | `8f7a4e8f49c520efe79955175c4d289c0f2c57a1617ca4aca828450c203fc0b3` |
| analyzer/result.md | `4f2eea85d1b24eb69255e2d70ccff08806ee2d5f843d2f6377e4caa6cf505061` |
| workout_discard_test.dart | `0b962d8aadc1e233b42e6506b1bc78e5b8c95b826c4d9b1c04ffa2a4ab937578` |
| U9 result.md | `babcf07dd92215d1dfeff6f6925550515884de55f09373ed953516ad7d881a37` |
| binding-checks.json.gz | `6c8185a0cb83ba20d0aad74714435f0961600eb73344f55ebaf70ee9facb43ec` |
