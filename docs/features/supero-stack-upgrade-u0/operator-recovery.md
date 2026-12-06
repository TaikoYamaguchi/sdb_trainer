# Operator recovery and dependency investigation

Owner explicitly requested active assistance rather than routine technical blockers being left for owner decisions. Author /root continues existing U0 task and worktree; no second implementation owner. Original failed baseline at 960d1ffd is retained in git and existing raw evidence. Official task recovered through tech_spec_patch, independent spec_validate and plan_validate, now implementation. Reviewed source amendments and reports are committed; no main/master merge or deployment performed.

## Bootstrap repair

Commit f48368e3b2240518f26ccc583e5c7d75b9c8b539 removes only index=True from six specified plain JSON model declarations. Other model bytes preserved. Independent pre-runtime review approved unchanged guarded safety code and exact model patch. Fresh disposable ca78730adefe was author-executed and independently re-executed: import/DDL probe0, positive5passed, unchanged fullbaseline3failed6passed13errors. Original baseline remains FAIL; repaired baseline is separately classified; G0 passes only within this synthetic test boundary. Guarded cleanup and actual resource absence were independently confirmed. See bootstrap-runtime-review.md; no full backend or U0 success claimed. Alembic JSONB/model JSON drift remains U1/U6.

## Flutter scratch investigation

Official pub.dev package API metadata fetched 2026-12-06. html_editor_enhanced remains2.7.1 with visibility^6 and file_picker^10 constraints. Examined enhanced_plus2.6.0, enhanced_fork2.5.1 and quill_html_editor2.2.8; their older constraints do not establish a compatible latest replacement. flutter_quill11.6.0 requires Flutter>=3.44/Dart^3.12; official source3.50.2/Dart3.14.2 scratch SDK meets declared bounds. flutter_quill and HTML conversion packages observed MIT LICENSE text locally; whole graph license/advisory review remains pending.

First alternative replacing editor with flutter_quill11.6.0 + vsc_quill_delta_to_html1.0.5 still fails: its visibility_temp_fork requires Windows visibility^1 while direct visibility7 requires^2. No downgrade or override applied. Second attempt additionally declares latest file_picker13.4.1 for existing direct import and has the same visibility conflict. Third scratch attempt removes the direct visibility declaration, retaining Flutter Quill's supported graph, and resolves258 packages (exit0). All other latest direct declarations retained. This is a candidate requiring equivalent keyboard behavior via Flutter framework insets/WidgetsBinding observer in U2; existing listeners unfocus when keyboard hides and must preserve hide/show/focus/dispose/mounted behavior across six screens. No app manifest/lock/UI source was changed. This is dependency resolution, not build or functional qualification.

Candidate replacement must preserve current notification HTML posting (getText output/server payload), editor initial content, undo/redo/clear/focus/selection, toolbar features including tables/media/link/style/code behavior where present, image/file-upload callbacks and Android/iOS rendering. HTML conversion may change markup; rich-text/table/media round trips and server/render compatibility must be independently characterized before choosing replacement. API names or solver success alone do not satisfy equivalence. U2/U4 own implementation only after concrete plan independent approval. No latest-stack success or U0 exit claimed. The original editor remains a documented blocker until equivalent supported choice is approved; investigated candidate is not silently adopted.

## Evidence hashes

- `editor-alternative-first-failure.txt` SHA256 `0c5585ecfebd7e71ffa01388774bbea1a0b52eca69462980499373579ea0f36d`
- `editor-alternative-resolution.txt` SHA256 `f2a06f16002d08228c9a44c92bb1ff21c29a3b33eefbf79246e45ebf87fa9bb7`
- `editor-alternative-second-failure.txt` SHA256 `0c5585ecfebd7e71ffa01388774bbea1a0b52eca69462980499373579ea0f36d`
- `editor-alternative.pubspec.lock` SHA256 `71c388f8cdae2712ac91a93ad0b80d6453966fdb8e10ae52fef14f82d4f0441a`
- `editor-alternative.pubspec.yaml` SHA256 `4fe90aec98b5ddc1bf802603bfe9706e797c6ea5ffecedf3563e128a7b3b12f8`
