# Independent review of interrupted logout

Session /root/clear_control inspected fcb6413d80148953c3991db4c9ffca62d0cc1327 and evidence 15cfbbb0ba2d976d8c7e32e0fe600b4603377ec3. PASS for control integrity only. Score 100/100 (integrity 30, behavior 30, safety 30, limits 10). No deductions or control blockers.

**High severity product defect.** account_session.dart lines 76, 115–124, 269 and 302–330 accepted the advanced revoked generation without absence checks on retry. In five same-controller retries and five fresh-process restores there were zero further deletes, no verifier calls, null restore and login available at generation 2. Lost marker reply and thrown email delete left both keys. A thrown or ignored token delete left the token. Ignored email delete left the email. Theme, exercise list and timer remained. Direct legacy readers exist.

The only account-key writer found in Dart or Runner is the platform operation behind the serialized singleton. Other storage writes target separate keys. Multiple scenes are disabled. Serialization applies per controller and isolate. Activation writes the pair first, so cleanup must protect in-flight writes and newer generations.

All 26 archive members matched scratch and the index. Product bytes, Flutter 3.50.3, Dart 3.14.3, enforced lock, restored lint, 61 original passing identities with zero skips and 194 infos verified. Read-only review of sources, projection, sandbox and logs without another Flutter run. Fresh processes reconstructed the revoked marker and presence flags. No native Keychain, UI, device, provider or operational evidence.

| Input | SHA-256 |
| --- | --- |
| account_session.dart | 6c3b014958bdc8718a1907d276ad91c4ba26391ddeb0acc5b6143ff7729e135d |
| control.tar.gz | f57103bd760ef808c5168f1e03e17d887e86c38d7634d3696ba3c9b47c2da283 |
| control-members.json | 5a706132d68861c56370f7f354740a634d965b6375cd2ec3406ce281b1052cb0 |
| control_probe.dart | b22aa3df9bfbb9abfa54617f50acd702ccf91051e5eca298a3f554173e39122f |
| Same-controller log | 384b11babda0ee61bb677e7554fe25a3bd302abae6cf0ebccf5cf84628a9251d |
| Cold log | 15ec317b830d47b3012fa5b5d9fe742b25b75d6fbb217c3c7dd8dd0e8dc25a53 |
