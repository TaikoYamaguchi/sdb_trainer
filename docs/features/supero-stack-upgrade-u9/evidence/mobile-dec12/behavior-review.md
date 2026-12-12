# Independent mobile plugin and caller review for #14

Session `/root/prior_cases` approved the scoped local behavior change on `944b764ec7e7b0bb152de747197760f66639c302`. Its 18 named checks passed on both the previous and candidate dependency graphs, with zero skips and the same identities. No scoped product findings are open.

| Input or result | Previous | Candidate |
| --- | --- | --- |
| Product | 1bf369a032a9ba052ba55833cf8b6c8351f4f7bc | 944b764ec7e7b0bb152de747197760f66639c302 |
| SDK | Flutter 3.50.2 / Dart 3.14.2 | Flutter 3.50.3 / Dart 3.14.3 |
| Dart executable SHA-256 | 0125f47cdcc30b9188b086ede0172db59e6928ba0c49539955f06b80ce7f17af | 5c24e539615371c23640cd9a55b3ad67fef0b5569544430cf55128a5be8c9f47 |
| Raw Flutter machine output SHA-256 | ffe508030858fc7856cf1298a4fb6506c9a697e035516cd7892e60b3830709aa | 69d957e04314e4a1828b8cb134eeb74b987b911e58df02cd21ac4cf095d48312 |
| Final command exit | 0 | 0 |

The reviewed plan at `d5af8978` had SHA-256 `f21d819bad45fb8a6a02ea777ec44c890dd90ff174fa58a220f249db8ccc460d`. The allowlisted U3 projector used Git object inputs and synthetic native configuration in independent scratch directories. Offline dependency setup enforced each source lockfile. Each projection preserved its tracked analyzer configuration and all 626 verified manifest entries. Both used application lib tree `c052ce43aee352bbfadac969c0049151d2c7deed`.

## Behavioral evidence

- The registered Darwin picker translated cancellation and preserved order and bytes of two actual temporary files through the platform channel. The application notice editor left content untouched on cancellation, encoded two ordered image payloads in one insertion and displayed a failure without partial insertion for a good image followed by an empty file.
- The camera permission route handled granted and denied responses and a disposed caller. The notice renderer exercised text, table, image fallback, link and video dispatch. Notification routing covered deduplication and disposal. The SVG asset loaded with the requested dimensions. Provider state and navigation survived route push/pop.
- Four feed banner tests covered successful load and failure in Android and iOS test target modes. The actual plugin channel received events for the registered numeric ad IDs. The widget harness observed AdWidget and platform view creation, replacement of the owning feed, late callbacks for the old ID and exactly-once disposal of each owner. All native and advertising responses were synthetic.
- Byte-level HTTP/cache checks used the package's cache manager and HTTP file service. They observed one fetch per cached resource and HTTP 404 handling. The actual feed menu requested text-only sharing for an empty image list. Three ordered image references issued two controlled HTTP requests, reused the first file path and delivered the right bytes and order at the share receiver. Storage controls exercised existing directories and unavailable-directory behavior.
- Across six generated platform lists, plugin identities, dependency edges and native build flags were stable. The counts were iOS 27, Android 30, macOS 22, Linux 14, Windows 17 and Web 19. The complete graph had 90 entries. The generated Dart registrant retained SHA-256 `88f03bc93e068092b1f878638c963fdc517e0ec2b7606617f110241434c33ff0`. Eleven picker, permission and ads plugin manifests retained their platform registration declarations. Both Objective-C build hooks emitted real macOS arm64 Mach-O assets. Package locations, manifests and per-run asset digests are in the native observations.

## Findings, scoring and limits

Open scoped findings by severity were zero critical, zero high, zero medium and zero low. Score 100/100 for this local review, with 25 each for exact input and six-platform graph, picker/editor/permission and renderer behavior, ad ownership/callbacks, and storage/cache/share/navigation. No deductions. Early scratch fixture work corrected enum and local SQLite adapter setup before the final matched runs.

Real OS picker and permission dialogs, production advertising and backend services, field OAuth/FCM, signed devices and native cross-compilation for other platforms were outside this replay. System share, SQLite metadata and platform views used synthetic native receivers. Device evidence, official CI/native qualification, original-suite verification and the other U9 release gates retain their separate requirements.

## Reproducibility

Run the included `project.py` in the approved queue workspace with the recorded two SDK and compiler inputs, then `sh run.sh before` and `sh run.sh current`. The final Flutter command and every suite path, case identity, input hash and raw output hash are in `observations.json`. The exact replay data and scripts are in `behavior.tar.gz`.

| Receipt | SHA-256 |
| --- | --- |
| behavior.tar.gz | bc49cd43f73153c43b81044c5736ae10ec1d8187c9e85f02bc32d6d0588e999a |
| observations.json | 9c2cdab4398e321ec057ca09257db11edd3dea6e075be1bb8c561b034fd4e157 |
| native-observations.json | fb19e6b013438ee31d16df89b1430660407076b512297fc60fbe4f1a160041fc |
