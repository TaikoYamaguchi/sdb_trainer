# Independent G4 peripheral fixture review

**Fixture verdict · FAIL** at `2a69a3d1c2eeb866735d2f03ca08a368ab003e0d`. Three significant failure paths remain. This checkpoint used the shipped profile controls, timer provider plus registered platform adapters, and feed card lifecycle. No live contacts or ad servers were used. Physical and provider rows remain blocked.

1. **High · overlapping workout starts leave contradictory timer state.** Two routine starts entered before the first secure-storage write completed. The provider emitted two show(0) calls, created two periodic tickers, then reported `isstarted=false` while durable `sdb_isStart` was true. The first ticker remained active after the second ticker replaced `timer1`. `routinetime.dart:112–146` decides to start before asynchronous persistence and inverts shared state afterward. The real exercise start button invokes this operation without an outstanding-action guard at `each_exercise.dart:1091–1105`. The reproduction called the actual provider at this asynchronous boundary and explicitly cleaned up both synthetic tickers. `timer.log`.
2. **Medium · failed timer removal survives a fresh provider.** After one successful show(0), the recording notification platform rejected the first cancel(0) with a transient error. The provider had already marked the timer stopped and persisted the stopped state. A fresh provider restored that state without another cancellation after the platform recovered. The fixture retained the previously displayed timer notification, inconsistent with both durable and visible timer states. See `routinetime.dart:148–162,167–201` and `timer.log`. This demonstrates the client's omitted retry against a recording tray model, not the state of a physical notification center.
3. **Medium · a layout change permits a second invite-sharing handoff.** The reviewer opened the Profile invite entry, tapped the actual share confirmation, kept the recording share operation pending, changed Flutter's logical viewport, then tapped the confirmation a second time. The share adapter received two calls. Two immediate taps without the intervening layout change coalesced to one. `_shareConfirmButton` in `util.dart:319–355` gives each new widget build its own `sharing` variable. See `invite.log` and `profile.log`.

## Verified interactions

| Surface | Observed fixture result |
| --- | --- |
| Profile invite | The real Korean invite entry and confirmation produced both shipped store links and a nonempty share origin. A canceled share dismissed its dialog. Injected absence of a handler surfaced the Korean error message. A late successful return after the dialog closed did not pop a subsequently pushed page. The resize failure above remains. |
| Profile support email | A synthetic email-sender platform was installed before the Profile widget or composer was created. Two taps while a call was pending produced one in-memory composition carrying the synthetic account email, nickname, support subject and one recipient. A canceled result returned safely. A new explicit gesture with a simulated unavailable handler showed the existing error dialog. No OS composer or message was sent. |
| Profile rating/store | The shipped rating control requested `openStoreListing` with iOS ID `6444859542`. Two taps coalesced. An unavailable handler surfaced an error. A separate late failed return after leaving the profile did not surface that error on the prior route. The existing store adapter tests separately exercised Android official store, generic market, HTTPS fallback, all handlers refusing, and an iOS write-review URL decline. Native rating prompts and store UI were not exercised. |
| Workout timer | The actual provider and Android/iOS Flutter notification adapters emitted show(0), restore/show(0), cancel(0). All calls used the same timer ID. The test checked the existing timer payload and Android chronometer channel, start milliseconds, ongoing flag and restored routine index. Storage, notification center and timekeeping were synthetic. |
| Feed banners | The mounted FeedCard and real Flutter ad-manager methods used a known test ad unit and a mocked platform channel. Native no-fill for ad 0 disposed it; ad 1 replaced it after an ad-slot change. A stale loaded callback from 0 did not render. The current ad 1 rendered the exact matching AdWidget and was disposed upon slot removal. Ad 2 was disposed on unmount and its late callback left no exception. The exact method sequence was three load/dispose pairs with IDs 0, 1 and 2, one of each method per ID. |

## Evidence and reproduction

Review session `/root/u4_environment_review`. Flutter source tree `f58ff7f0136cd7a60c6d3ef79d096e58c6a3d734`. The 617-file pre-command synthetic projection matched the author-side projection byte-for-byte, SHA-256 `302885187cdeb601170871b17422d87d2450d456ac6df2dea29580aed94e6cc2`. The frozen SDK was Flutter 3.50.2 / Dart 3.14.2. Working directory `/Users/chanwook.lee/PJ/scratch/u4-peripheral-review.JbLREN`. `evidence.sha256` identifies tested source files, independent test harnesses and authoritative raw logs.

```sh
python3.15 -I project.py
cmp projection-hashes.json /Users/chanwook.lee/PJ/scratch/u4-test.qEdsNc/projection-hashes.json
sh run.sh pub get --offline --enforce-lockfile
sh run.sh test --no-pub --reporter expanded test/plugin_boundaries_test.dart
sh run.sh test --no-pub --reporter expanded test/reviewer_peripheral_profile_test.dart --name 'profile invite, email'
sh run.sh test --no-pub --reporter expanded test/reviewer_peripheral_profile_test.dart --name 'screen resize'
sh run.sh test --no-pub --reporter expanded test/reviewer_timer_test.dart
sh run.sh test --no-pub --reporter expanded test/reviewer_banner_test.dart
```

The existing plugin-boundary suite (six tests), primary profile interactions and feed-banner test exited 0. The share-resize test exited 1. The timer command exited 1 with two passing and two failing cases. Device-specific mail metadata, OS share/store experiences, on-device tray behavior, actual ad network load, signed update and the full G4 gate remain unverified. The reviewer made no tracked edits, sent no messages and changed no gates.
