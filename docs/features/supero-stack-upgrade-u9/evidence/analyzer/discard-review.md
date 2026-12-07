# Independent product review before workout discard correction

Session `/root/independent_g3_review` reviewed product `af95d62016af1c6c4df9568e9d65cbd55b4bab74` and evidence commit `b64d90f4d47f5587727f365c4d577fe614a6918f` against the approved analyzer plan. Verdict **needs_revision**, 92/100, with an eight-point deduction for one P1.

The reviewer opened the real EachWorkoutSearch back dialog, replaced the editor while the root dialog remained, then confirmed. Both the workout and search providers received one late write. The shared workout backup could overwrite the replacement editor’s work. The pinned SDK retained the old widget reference, so the observation was a write, with no exception required. The probe also reproduced on the original control. Both executions used `flutter test --no-pub --machine test/discard_lifecycle_test.dart` and failed with exit 1.

| Independent observation | SHA-256 |
| --- | --- |
| Single-case source | `5a00e0415849539562e6b72d97a858c3022699cd103bc6d20c9984043552726a` |
| Raw machine events on 2c9c69ba | `f9d3f45bfd43ec099e476a128cda153252041cbd47f34abd1062cd72666c6d89` |
| Raw machine events on af95d620 | `d06668080acef97eb515acf664d7b0b6288b83aeb339f58949dd1f9a94c656b2` |

The reviewer checked 19 archived analyzer lists against raw output, 14,958 one-to-one diagnostic links including the 19 manually explained mappings, and all seven submitted evidence hashes. All 61 ordinary, 15 supplemental and ten earlier focused tests passed on independent replay. The reviewer reproduced the public named-argument compile error, the compatibility export’s filename lint and the dependency lock reclassification. Those passing cases left the detached-editor write uncovered. The reviewer requested a guard ahead of provider and controller accesses, preserving the active flow. Native, physical-device, live-provider and deployment claims were outside this review.
