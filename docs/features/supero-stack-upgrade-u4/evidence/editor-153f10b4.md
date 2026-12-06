# Independent notice editor checkpoint

**Scoped verdict · FAIL** at `153f10b4c03ad7b7164d36ebc468f8d7b8be3989`. Session `/root/u4_environment_review`. Of thirteen targeted tests, twelve passed. A held notice editor still accepts editing through hardware activation of its internal toolbar.

**High · read-only notice draft can receive a content mutation after an ambiguous dispatch.** The actual Submit control put a two-stage submission into the inspection state. The recording WebView observed `superoEditor.lock(true)`. Its internal HTML toolbar button remained enabled and focusable. The test focused this real button, sent an Enter key, used the editor's HTML dialog and confirmed a different body. The WebView received one `superoEditor.setHtml(...)` with the new content. The original submission recorded one create. `notification_editor.dart:271` gates the internal buttons on readiness, and the HTML handler at 379–384 can open the dialog and set HTML after the snapshot. The enclosing `IgnorePointer` does not prevent keyboard activation. The parent’s outer Undo, Redo, Reset and title controls were disabled. This test proves dispatch of a content mutation through the editor bridge. The native WebView was represented by a recording platform adapter. `sheet.log`.

**PASS · picker and file-read serialization.** While the real editor awaited the synthetic native picker and then independently awaited the selected file’s byte read, the create count stayed zero. When the read completed the bridge recorded image insertion before DOM lock and the subsequent snapshot. The frozen draft retained the title, image DOM position, MIME and bytes `[1, 2, 3]`. The submitted operation recorded one create, one upload, and one inspection read. `sheet.log`.

**PASS · inspection preserves the original draft.** The actual inspection action opened the bottom sheet and displayed the known ID 42 and one attachment. Dismissing the sheet preserved the same editor state object, its original title and the pending held submission. No extra create or upload occurred. The focused regression test verified the held state, title and disabled outer controls after dismissal. `sheet.log`.

**PASS · disposing the editor aborts an outstanding create at the transport.** The real Flutter editor, provider and repository sent an actual `http.AbortableRequest` through `IOClient` into an IPv4 loopback TCP receiver on an allocated local port. It read one complete 296-byte HTTP request, including the synthetic JSON payload, and withheld the response. The reviewer popped the editor. The receiver observed EOF, one request was sent, the abort future completed once, the client closed once and the original page was visible. This demonstrates transport cancellation after dispatch and preserves the possibility that the server already accepted the write. `abort.log`.

All ten repository editor route and submission controls passed. Synthetic provider/WebView/file adapters observed sequencing and UI behavior, whereas the cancellation test separately exercised a real loopback socket. Real OS picker latency, device keyboard and native WebView JavaScript execution, actual server persistence, and the full U4 gate are outside this report. No repository or gate changes were made by the reviewer.

## Evidence and replay

Working directory `/Users/chanwook.lee/PJ/scratch/u4-editor-sheet-review.qk4q2C`. Spec SHA-256 `30d1d787fb599d9c0eb148aa71e0d9a0a973485e4c266717437e3b0689a51273`, plan SHA-256 `cae0db9e638308449b5930f53dc82d2f6d3ac9b5e3085a3b3fb6402505f9bcfb`. Flutter tree `01221960643da7cc2311721d3ae757490fbf57c3`. All 617 original projected file digests matched the author-side manifest byte-for-byte, SHA-256 `c70c2fe4dad3226a1bcd751629ec95901e4a5327385a74e9500c66312ce330bf`. The editor widget SHA-256 is `1276ea803cd5b203ed9afc9b2be4dff2ff33123a3d7d88ad733a49af2159bc1c`, the editor route `53a95cfa30f12fee52c5be6f7789b9d6ae5f826236cd055f678bef3d39b342ee`. `evidence.sha256` records test sources and raw outputs.

```sh
python3.15 -I project.py
cmp projection-hashes.json /Users/chanwook.lee/PJ/scratch/u4-test.kqoeEB/projection-hashes.json
sh run.sh pub get --offline --enforce-lockfile
sh run.sh test --no-pub --reporter expanded test/editor_route_test.dart test/notification_submission_test.dart
sh run.sh test --no-pub --reporter expanded test/reviewer_sheet_test.dart
sh run.sh test --no-pub --reporter expanded test/reviewer_abort_test.dart
```

The shell wrapper uses the pinned Flutter 3.50.2/Dart 3.14.2 toolchain with an isolated cache. `reviewer_sheet_test.dart` exited 1 with one pass and one failure. All other listed commands exited 0.
