# Independent notice editor checkpoint recheck

**Scoped verdict · PASS** at `d9b7052bdb3c13099e97cc59f194d3f8e330c590`. All sixteen test executions passed, comprising twelve repository tests, the three unchanged independent cases and one additional sheet-spinner assertion run. The specific keyboard finding from the preceding review is resolved. No full U4 gate was advanced.

1. **Held editor blocks internal HTML toolbar activation.** After dispatch became ambiguous and the WebView received the read-only command, the same actual HTML button that admitted keyboard edits on `153f10b4` was disabled. Its focus node did not accept focus. A hardware Enter event opened zero dialogs and sent zero `setHtml` mutations. The recording provider observed one create. The original independent test file was reused byte-for-byte. `sheet.log`.
2. **Picker and file read finish before the snapshot.** Submit remained at zero creates while the synthetic OS selection and its subsequent file read were independently held. The real Flutter editor sent the picked image insertion before the lock and snapshot. The preserved payload contained the synthetic image bytes `[1, 2, 3]` in its original DOM position. One create, one upload, and one refresh were observed. `sheet.log`.
3. **Inspection preserves the original editor and draft.** The sheet displayed known notice 42 and the one-attachment count. After dismissal, the identical editor state and original title were present, the submitted draft remained held and the outer toolbar was disabled. The separate spinner check allowed the actual animation scheduler to settle while the sheet was open and found zero progress indicators, including covered elements. `sheet.log`, `spinner.log`.
4. **Popping the route aborts the real client transport.** An IPv4 loopback TCP receiver consumed one complete create request and left the HTTP response pending. Popping the actual editor finished its AbortableRequest trigger, closed its client once and caused the peer to observe EOF. Counts for socket, request body, send, abort and client close were each one. The app returned to the originating page. `abort.log`.

## Evidence and limits

Independent session `/root/u4_environment_review`. Flutter tree `7bde352cae699812d8d85e78e8aff36cbc289824`. Pre-command synthetic projection of 617 files, SHA-256 `25ff104dda232926427ede114b8b18821e6394818a1bf8cfbfd61e066d0e3a8f`, matched the author-side manifest byte-for-byte. Editor widget SHA-256 `f1341be43a204933998eb08ce149f574d40ba42442aa334ac1c7b68855a33504`, editor route `73464cb6e12df7392277c4aef1800879493321ef557f72138673baa3f1b61d3b`. The preserved original review SHA-256 is `2805e10b6416b9b6fdb5822c9e0e2b64af9752dc852c81c2158cf91482b5c533`. Its independent sheet test and TCP test sources retained SHA-256 `d0a464081247f3e67dbe90310218e331f92f6042f32aff210e0fd1769c3b9b1a` and `9e5a86904d4fa29a1b0504b7f8615f94c3f57afcb255a5e3d847f9de53160a4c`, respectively.

The native picker/files and WebView were represented by controlled test adapters. The test used actual Dart widget focus, keyboard action, navigator, submission and HTTP client/socket as specified per case. It did not execute native WebView JavaScript, use physical input devices, verify server rollback, or assess unrelated phases. The reviewer made no repository or gate changes.

Run from `/Users/chanwook.lee/PJ/scratch/u4-editor-sheet-recheck.TS6A8V`. Every command below exited 0. `evidence.sha256` records authoritative inputs, harnesses and outputs.

```sh
python3.15 -I project.py
cmp projection-hashes.json /Users/chanwook.lee/PJ/scratch/u4-test.Qyesrg/projection-hashes.json
sh run.sh pub get --offline --enforce-lockfile
sh run.sh test --no-pub --reporter expanded test/reviewer_sheet_test.dart
sh run.sh test --no-pub --reporter expanded test/reviewer_abort_test.dart
sh run.sh test --no-pub --reporter expanded test/reviewer_spinner_test.dart --name 'held selection'
sh run.sh test --no-pub --reporter expanded test/editor_route_test.dart test/notification_submission_test.dart
```
