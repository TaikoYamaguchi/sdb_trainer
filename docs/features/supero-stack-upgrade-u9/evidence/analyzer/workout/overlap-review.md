# Consecutive workouts and durable side effects at 81c9b73a

Independent validation session /root/pagination_review. Queue job job_20261212T050006Z_d2b43532953e. Product `81c9b73a501ae8c9cd4793bec30aaaa15e70a485`, Flutter lib tree `c052ce43aee352bbfadac969c0049151d2c7deed`. Starting publication `4ab33ae6338b98646382c72388f214e4b96ad91a`. Workout plan SHA-256 `8de9bc845a40bf4cf6ac694a5de986e033afe61d38bb77709d45316c95f08925`.

Compatibility addendum SHA-256 `cae3fc7dbf3194cb3cdb4dd87eee5f3828228ea9911d080ee059f7a434beecc7`. This session replays the overlap and durability controls after the public interface corrections. Direct external consumer, override and draft compatibility assertions belong to the dedicated compatibility review.
Verdict **PASS (assigned overlap and durability scope only)**. Regression score 20/20 executed scenario assertions, one deduction per failed scenario. Analyzer {'info': 233}, exit 1. Original suite 61 identities passed, 0 failed, 0 skipped.

## Findings

The exercised cases have no remaining major, minor or advisory finding.

## Commands and evidence

The frozen projector used only tracked sources and synthetic configuration. In the isolated offline runner, execute the commands recorded in each JSON receipt. Commands include the following.

- `python3 -B measure.py eighth 81c9b73a501ae8c9cd4793bec30aaaa15e70a485`
- `flutter pub get --offline --enforce-lockfile`, then restore the tracked analyzer configuration byte for byte.
- `flutter analyze --no-pub` and `flutter test --no-pub --machine` on the unaugmented projection.
- `flutter test --no-pub --machine --plain-name 'wire ExStart <case>' test/<fixture>.dart` once per named case, fresh Flutter process. The per-case JSON gives the verbatim arguments and full-output SHA-256.

| File or fixture | SHA-256 |
| --- | --- |
| receipt.json | `294c6750234c83ac8878570c0816baf665c9169f74433038a0ad453c5bb76a49` |
| occurrences.json | `cd408c4876bc8cb2aa288d97a297859c918c98ec6410a783d3a6051c9c2e1f05` |
| measure.py | `b7ddfd4036bb37d914abbe39b61e049ba88898eb2bbee806a59d672bf0e325e4` |
| two-receipts.json | `2e7884e8358aa8dd3fcf0ab10421f33ddd9f0e33ad1bf1ae26b8ea85e926fcb4` |
| preferences-receipt.json | `73f71502d8d6192fb0a5f3d0ec0ec6427797765171c99fd3dda6890a51fdfb37` |
| history-order-receipt.json | `d913bc32b67912f341b90f1b13c6a2f659be23a2a321dfb70b373f396cdda5e0` |
| mixed-order-receipt.json | `b77e0ade6ca50bb87a6d62bb3c5476ee7aed747efe8d06db8f6b608ac6caf8bd` |
| duplicate-order-receipt.json | `3d57edef5387102b3c79fe40351373c6b841bb51d54ec9d55cad524189b50890` |
| flutter/lib/src/utils/workout_finish.dart | `c6062439d0604297bb9da4acdf6ffcd80bfe55b5cef5af9804db3a1551d3da9e` |
| flutter/lib/providers/routinetime.dart | `8f87831f4c18c08dbc39d3f80c0bcfa7de20f4da1fb5598057a402e41dcbdf74` |
| flutter/lib/providers/userpreference.dart | `6694eaa902ffdf943616abb0aa6b265bd5e2a204218b7e7fafd45480fdb8669f` |
| flutter/lib/providers/historydata.dart | `faf3c94ab6b8d402a49eede041343eeccbae85c4f308c6a185733dfe219a1db4` |
| flutter/lib/providers/workoutdata.dart | `a7b5afe0c96ab9a61076658e9f9a9df9d54fcec5ddcf5185f8fe800999c7ab14` |
| flutter/lib/providers/exercisesdata.dart | `37113f7c56fa637d1fcf66e8a58c513b65701d31f71019edb08e31a25e3037b7` |
| flutter/lib/pages/feed/feed.dart | `931e66d09f476425c85046742045532061773972aeca17c26a7a332652bc355e` |
| Exact fixture for two-receipts.json | `34c455bf23b96015828f1af4ef350eb79e14250fe45475c24b7b0663f815311a` |
| Exact fixture for preferences-receipt.json | `3b87a2321cc1a385815289d92bf570a8e2b1806baf4190c3e49235ae3e3c7ebf` |
| Exact fixture for history-order-receipt.json | `1b66ccd55cc3fe75b80fbfd8e19320b0d54585c29dd49517860112664b6dcf10` |
| Exact fixture for mixed-order-receipt.json | `dbe7d0d5ddc66a07d2a100578e278057ca4c8f9dc5af6d55c5b1152993777fae` |
| Exact fixture for duplicate-order-receipt.json | `c2388166a43732031bdd398a557a2d8999384bb6a5f0663d87d04ebe9e17e61a` |

## Receiver and persistence results

Each real confirmed ExStartButton run uses the product timer, persistence APIs, history clients, models, the shared provider’s own and all-history feeds, summary and Navigator. Synthetic public platform channels and an in-process intercepted HTTP receiver record requests, snapshots, acknowledgements and local state. The receiver supplies distinct positive history IDs 39 and 40; each run keeps its own selected weight, including the later 160 record.

| Case | Exit | Observation | SHA-256 of raw Flutter output |
| --- | ---: | --- | --- |
| accepted | 0 | 2 POST, 2 catalog PUT, 2 workout PUT. Preference 'Other run'. Timer active False. | `4bdafa6db24c36a924425d1e860af590cd9f5fc27adb048662af3939e64cabf6` |
| definitive rejection | 0 | 2 POST, 2 catalog PUT, 2 workout PUT. Preference 'Other run'. Timer active False. | `7ab6444a0d5f5116ba539c5f5e5f177c20a7f5f29fd4451020794af9a84ef2c4` |
| ambiguous | 0 | 2 POST, 1 catalog PUT, 1 workout PUT. Preference 'Other run'. Timer active False. | `2b7fe883414dcae92647d7e691af96f75ce2dda5ee0b0dd2fb0adf3b423a768a` |
| same slot | 0 | 2 POST, 2 catalog PUT, 2 workout PUT. Preference 'Active run'. Timer active False. | `a0830d20f55c4c4399b50636aa5e5de1974ec2566231a02d1bf979872ab02d35` |
| new catalog | 0 | 2 POST, 1 catalog PUT, 2 workout PUT. Preference 'Other run'. Timer active False. | `cff2794e217c03ac90f1280b1389c82df82744197ebe18acf74c40d0957fa606` |
| new workout | 0 | 2 POST, 2 catalog PUT, 1 workout PUT. Preference 'Other run'. Timer active False. | `073c2d79c2aaffff0dc925c5e3eca0972a102f79cee98a7063e3b99d9de89056` |
| failed refresh | 0 | 2 POST, 2 catalog PUT, 2 workout PUT. Preference 'Other run'. Timer active False. | `94f088f37113684634feceb256672f4af844efcbb8961e95aa721fd9273567c1` |
| new timer during stop | 0 | New timer active True, durable start 'true', index '1'. Native events ['show', 'cancel', 'show']. | `e9686e489bb0b426b78c6de10c71e7738ee21d55ea92c86576a2550992257ac7` |
| foreign exercise | 0 | 2 POST, 1 catalog PUT, 2 workout PUT. Preference 'Other run'. Timer active False. | `cf511e37cbd44e8b8bb4f1d4c5dc4ecf774194a9701ffabb40ba67c50868f32c` |
| foreign workout | 0 | 2 POST, 2 catalog PUT, 1 workout PUT. Preference 'Other run'. Timer active False. | `7964fb87b53d75b25b2854dbc1e24ee379e3267f93af04de3dbfe7d02b07255e` |
| changed other routine | 0 | Sets [False, False, False, False]. Other routine 'Newer draft', timer active False, preference 'Active run', workout PUT 0, summary 1. | `c45b15a9815534d16461959d1a6312e8f6ebe8fd762569874750142ff5a8a3d9` |
| new record before ack | 0 | Sets [True, True, True, False]. Other routine 'Other run', timer active True, preference 'sentinel', workout PUT 0, summary 0. | `3ed58854547964b0a0dc83fb08480e3ead4f011fa195af9d9186b199fa89c558` |
| new run before ack | 0 | Sets [True, True, True, False]. Other routine 'Other run', timer active True, preference 'later selection', workout PUT 0, summary 0. | `00ecb8ccf45562fb1fce0080d330262f11738bcf59fea8d89da59c8972b02e9d` |
| new preference before history | 0 | Backing writes ['Later selection'], cached 'Later selection', after backing reload 'Later selection'. Timer active False, record 39. | `7b5fc1314ca5247a94baec95f8782bfd3b0dc3e071b1c4be667aa88dabaf73b2` |
| new preference during storage | 0 | Backing writes ['Active run', 'Later selection'], cached 'Later selection', after backing reload 'Later selection'. Timer active False, record 39. | `8d6f833863b6c89321943f468d0b813901ca2599f7c6b2d99d4a09cf4b2b5e23` |
| old history snapshot last | 0 | Stored [39, 40], own/all before old GET [39, 40] / [39, 40], after old GET [39, 40] / [39, 40]. | `2ef568f8e59e70dcb42ed0e922551f528d594006625690f5d20c7d96acd44d22` |
| generic then workout | 0 | Own [39], all [39], all displayed names ['prior']. | `0127ba1e3f83caf7e97708311b9f23c1fa354b6c23821952aa682b5683469397` |
| workout then generic | 0 | Own [45, 39], all [45, 39], all displayed names ['new full', 'prior']. | `a4b71d48c761d0288143817797a388d012ed6a3809b1ace53f2e35ab2a91ac43` |
| page during workout | 0 | Own [39], all [39, 29], all displayed names ['page edit', 'page tail']. | `8be205e0853e2cfc31ccede596796b5baa9cccc933c34f5a56ef4730947b7840` |
| duplicate page during workout | 0 | Own [39, 50], all [39, 50, 29], all displayed names ['saved', 'current', 'page tail']. | `229530fef049b79f4427740286511596d11b57626e0833b89b020b5a5244b73d` |

## Previous Feed pagination replay

All 9/9 original controls passed. The nine established tests ran through the original Feed library with the existing same-library observer in the scratch projection, including the actual scroll listener. SHA-256 of raw Flutter output `fd4d133e1dca48b1f267f1220251f2ecaf67946a20ec08d86145279429f8b9cf`, receipt `9beec1efd38a686f311cc58596896451c425a6d31c97c0aef970b8f3db427fdd`, fixture `ef5509dd4c25f45995ae6f8562d7f04a2a372746c4745e86e35a82a352a42e0a`, observer `3e37cef63e2af532bc22075ce469e4acc06bea4d16a884b83770c75907f7d9c9`. Executed `flutter test --no-pub --machine test/feed_deletion_page_test.dart`.

## Limits

The preferences backing store, workout/catalog/history receiver, secure storage and native notification endpoints were synthetic. When exercised, the reloaded preference checks inspect the independent backing implementation. This session exercised ExStartButton through the real confirmation and finish pages. Other entry surfaces, fault cases, real devices, native builds, signing, service providers, field recovery, staging load, auxiliary tools, all G0–G7 gates, rollback and publication require their respective separate evidence. The default analyzer still exits nonzero. No release approval or deployment action follows from this review.

## Virtual dispatch through two complete workouts

PASS. The separate probe subclasses the production timer, catalog and history providers, records their original public method invocations and delegates each to its real superclass implementation. It uses the same real confirmation, timer and HTTP receiver. After initial setup the previous product a06ccc6978c182f18418086d8864278e35a9246d called ['timer:1']; its ordinary HTTP requests and visible histories still succeeded. That baseline failed the public dispatch assertion. The candidate called ['own', 'all', 'timer:0', 'timer:1', 'own', 'all', 'timer:1', 'catalog'], with 2 own GETs, 2 all-feed GETs and 1 catalog GETs, final timer active False and both stored history views [39, 40] / [39, 40]. Score for this separate probe 1/1. The 20 original focused cases retain their individual scores above.

Fixture workout_virtual_providers_test.dart SHA-256 9e789bd6e48ec3dbf64f1107494fb247e28d2b239ac2ad16440f44a477d56780. Baseline and product raw SHA-256 07794922764e649f43db69e7ed4b08e65fef2edc62e59d3dc91b42130e7af005 and a2b58e28de6800287449dc801cdf44b88050e8bf6e23394a78702eb3647bd3f7. Their receipts are virtual-control.json (4e3b6d924fd556c7b0df9c93745e93ca0ffcc45e93a49762aed54a66a3dad2b1) and virtual-receipt.json (17b33b262ed5b35d99319267c6dfea90e3cb3cdb96f3ea136cda4a8623ecde6c). The command on both projections was `flutter test --no-pub --machine --plain-name 'wire ExStart accepted' test/workout_virtual_providers_test.dart`.

## Detached asynchronous catalog reads

PASS. Three further cases mount the original finish UI using a catalog subclass whose public getdata override delegates to the actual asynchronous superclass read and returns immediately. The synthetic receiver holds each GET and includes an observable modified_number. A single confirmed finish must eventually publish that read. In the two-finish case both catalog PUTs have identical exercise lists and the second history and workout are distinct. The second GET returns first and the old GET is released last. A separate case edits the local goal while the old GET is in flight. All counts, complete wire requests and receiver snapshots are recorded. Additional scenario score 3/3.

| Case | Previous exit | Prior published modified_number | Final exit | Final published modified_number | Final goal | Raw candidate SHA-256 |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| detached single | 1 | 9 | 0 | 101 | 75.0 | ef05980d49646d0d60cce7021a5265848fead1fb6218a64dcb48febb6c451769 |
| detached newer writer | 1 | 9 | 0 | 202 | 75.0 | a87065b7e4bf81c2b35a3563a093af50052152c746c47da0386d45c320f81718 |
| detached local edit | 0 | 9 | 0 | 9 | 240.0 | 9446b4e06716b529b815419bb8a153bef55ca9d8676105a83f4ae3a2a49145a7 |

In the superseding-writer case the client and receiver retain both history IDs. Its newer workout weight is 110 and the confirmed set is unchecked. Fixture SHA-256 ce520da70ca5e52fcd266861b9e2a795039bc7b341e5575bbfac00d4b299ffe5. The 393f592e predecessor receipt is detached-control.json (8b756d3e20bc2d80794e6d944ba8ca969f5735417839835d1be4018cd5dba93a). The final receipt is detached-receipt.json (9aa9a88cc91b3876df77d54f290dfec01cc0446fc38371a14cc739fcd18b30e6). Commands are recorded per case. The separately confirmed detached reads and virtual probe supplement the 20 original cases, nine pagination cases and 61 original identities.
