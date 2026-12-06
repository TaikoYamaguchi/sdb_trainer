# Independent U4 saved-feed refresh recheck

**Pass for this checkpoint.** The FeedEdit blocker at d9b7052bdb3c13099e97cc59f194d3f8e330c590 is closed at 2a69a3d1c2eeb866735d2f03ca08a368ab003e0d. No outstanding finding remains for the two reviewed refresh paths. Independent reviewer session /root/u4_plan_validation. Approved spec SHA-256 30d1d787fb599d9c0eb148aa71e0d9a0a973485e4c266717437e3b0689a51273; plan SHA-256 cae0db9e638308449b5930f53dc82d2f6d3ac9b5e3085a3b3fb6402505f9bcfb.

The preceding revision marked even a successful save and two successful reads as an uncertain write. A separate control on that revision captured the runtime Future<dynamic> cast failure. This revision directly awaits the underlying provider results. The committed feedCard.dart SHA-256 is d4aaa3a1aea71b3d9a98e31a9c0f35d5315fdbcc6c8acbd88974614fd591d83d. The synthetic projection's SHA-256 for that file is e6f7b915c29ab74f9e1441c4ea0651210f50795d2398961b9e124034bbd96bae (test ad identifiers). [Previous checkpoint](../u4-feed-review-d9b7052b._t5tdu0o/checkpoint.md)

## Exact feed request sequence

The recording package-HTTP client exercised the actual FeedEdit with fixture athlete prior@example.invalid, history ID 7 and edited text saved.

| Case | Requests recorded in order | Visible outcome |
| --- | --- | --- |
| Both refreshes succeed | PATCH /api/history/comment/edit (200), GET /api/history/prior@example.invalid (200), GET /api/history (200) | Both provider lists contain the saved text, the original screen is visible and no retry appears. |
| Personal history refresh fails and user taps the Snackbar action | PATCH /api/history/comment/edit (200), GET /api/history/prior@example.invalid (503), GET /api/history (200), GET /api/history/prior@example.invalid (200), GET /api/history (200) | The editor returned to the original screen and displayed “저장되었습니다. 피드를 불러올 수 없습니다.”. Tapping “다시 불러오기” repopulated the personal history. Exactly one write was recorded. |

The failure path passed with both the UI callback and a separate control that tapped the actual floating save button and the visible Snackbar text. [Successful request receipt](successful-feed-requests.json) · [Tap-driven retry receipt](gesture-feed-requests.json) · [Tap-driven test log](gesture.log)

## Other checks

- Both held personal-history and program-list reads returned false at 20 virtual seconds. Successful read-only retries returned true; a late error from the original requests did not change the result. [Provider and feed results](refresh.log)
- At the same revision the ProgramUpload loopback receiver recorded one program create, one replacement PNG upload under acknowledged ID 71, a failed program-list GET and one successful GET after the Snackbar action. The file bytes matched the synthetic replacement. [Wire receipt](requests.json) · [Program test log](poster.log)

Tests used the exact target's synthetic projection and frozen offline dependencies. The feed used recorded synthetic replies; the real program form and Dio reached a private loopback HTTP receiver. Device releases, native SDK identity and OS delivery were outside this scoped check. No production data, credential, tracked source or PlaySpec phase state changed. [Recorded source, fixture and result hashes](digests.txt)
