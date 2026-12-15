# Transitive resolution preflight

Session `/root/solver_control` independently checked the scratch graph against remote `7036dae5264b742759031ce3bc173a9989f535ec` for issue 14 and `supero-stack-upgrade-u9`. **Control PASS, 99/100.** Formal plan, product and publication checks remain separate.

1. **Release blockers.** The default analyzer still exited 1. Of 24 outdated packages after the trial, nine more were upgradable, eight were resolvable with constraint changes, and seven remained constrained. G1, G3, native advisory, device, provider, operational and auxiliary requirements remain.
2. **Material change.** The supported resolver changed exactly the nine requested entries among 239. Only sqflite_common differs from the December 12 proposal, advancing from 2.5.18 to 2.5.18+1. Its sole library difference is the detection of END and END TRANSACTION in lib/src/utils.dart. Review raw and batch exits, subsequent writes, rollback, cold restart, legacy migration, key backfill and independent fresh/migrated index results. The application uses the cache in flutter/lib/src/utils/feedCard.dart lines 838–841.
3. **Constraints.** flexi_chip constrains animated_checkmark and widget_event. Picker/share packages constrain cross_file. Flutter pins material_color_utilities at 0.13.0 and flutter_test pins test_api at 0.7.14. encrypt constrains pointycastle to ^3.6.2. The installed vector_graphics_compiler caps xml at 7.0.1. Preserve those seven in this batch.
4. **Low, −1.** Dependency setup rewrote analyzer options. The author restored the tracked bytes and ran cmp before and after analysis. The scratch summary lacks separate time-specific hashes and raw process exits. Capture them in the product replay. The reviewer checked 626 projected inputs, all 231 analyzer locations including severity, code and message, and 61 passing identities from 27 suites with zero skips. Only the lock changed.

The reviewer used Git, gh api, SHA-256, jq, rg, Ruby YAML, and Python to compare projected inputs, machine output and official metadata. An unrelated manifest failed bulk YAML parsing, so declared dependency lines were also checked against resolved package paths. The review checked 19 public archive, license and version records, including the superseded proposal, and 16 latest records. No selected release was retracted. The targeted Pod solve retained the tracked lock. No independent Flutter invocation, native build or live DB, provider or device access occurred.

| Evidence | SHA-256 |
|---|---|
| [Trial](trial.json) | `78fa3c07b2023a43be6027565e973e8398621a0aa9c52699f5417fbbe31bd270` |
| [Old and new archives](package-archives.json) | `67f348045f67be142bcec946515b4b9534c9fb5acf2176a7e87806c407c0ef27` |
| December 12 proposed lock | `099c3dd8413dde19f737bb5649ac6d05cfb6d330111ce7e018509f782b35308a` |
| December 16 proposed lock | `23ed15491983ec740c258e5f19c704c8b1879d95218c070e4179ee725989c786` |
| Analyzer output | `562528177fcf29b23b1f7030eabda5a1fd2ff6df3e8a78ac4a949c04c0e6e7e9` |
| Machine tests | `b1522c86054709d310b27cc0a21a5ef7ecc6d40e289017dc9c703413778b268d` |

The author ran the U3 allowlisted projection, offline enforced get before and after the named upgrade, `flutter pub outdated --json`, the targeted CocoaPods 1.17.0 resolver, `flutter analyze --no-pub` and `flutter test --no-pub --machine`. The trial's outdated columns are current, upgradable, resolvable and latest.
