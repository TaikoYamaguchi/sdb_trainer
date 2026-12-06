# Independent chart re-review for issue #7

Reviewer session `/root/u2_chart_gate_review`. Target `a406560bf3ca6e68319dc9470fb7175fe2d35b76`. Verdict **needs_revision**, 96/100. Exercise-data replacement and tooltip contrast now pass. Two localized display corrections remain before product integration.

1. **Medium, sub-day labels across a year boundary.** A valid body-weight history from 2026-12-31T23:45 to 2027-01-01T00:15 produces three ticks, twice labeling different measurements “2027년 1월 1일”. Both midnight and 00:15 omit the time. The prior code records body weight with `toDay.toString()`. In `history_chart.dart`, the `crossYear` branch formats only year/month/day even when the tick is smaller than one day. Retain sub-day precision on those axes too. The independent regression `flutter test --no-pub --reporter expanded test/reviewer_newyear_test.dart` exited 1 (3 ticks, 2 distinct strings).
2. **Low, both body chart switch captions are clipped.** In the statistics dark capture the on label is blank and only the edge of off remains. The independent render inspection on both WeightCard and statistics resolves their TextSpans to the 48-point, 900-weight fallback with a double yellow underline. Both are constrained to 46×24. Use a resolved app text style on the control or captions; check actual glyphs after replay. The compact button’s 닫기 caption now renders correctly.

## Reproduced corrections and coverage

The original standalone reviewer regressions for changed set data and multi-year labels both passed against this commit. Replacing 66 with 52 under unchanged plotted coordinates shows all four rows in the first replacement frame. After settling, provider index is −1 and tooltip count is zero. The 2021–2027 fixture has distinct year labels. The new main tests cover within-day minutes. Captured light/dark selected tooltips are legible; runtime foreground/background contrast is 18.91:1 and 14.94:1.

I exported the exact commit into a fresh PJ scratch directory and replayed `python3 tool/compose.py REPO`, `flutter --version`, `flutter pub get --offline --enforce-lockfile`, and `flutter test --no-pub --reporter expanded test/comparison_test.dart` using Flutter 3.50.2/Dart 3.14.2. The suite passed 41/41. All 22 checksums matched before and after replay. This includes the 14 PNGs and JSON trace. The prior projection, real chart provider, four original chart placements, date spacings, marker/gradient/legend styling, pinch/double tap/selection bounds, post-zoom selection, disposal and fl_chart license remain verified against the frozen contract.

| Target | Raw SHA-256 |
|---|---|
| Manifest | `f1aee397a98de67b907835e01f070e37571cbb49977f0bedaa7723618c9d129a` |
| Adapter | `856cf7e2444fada5dde1bd4228919693c5d8f9245bc4bdca0a90b95d0cadec36` |
| Generated composition | `b46bced6b36a409a5a07dc8fcd91493be88f46313958b85ddfc1068030e17946` |
| Real chart provider | `0fe1d654df5711764adb9d8e21ba13b9e16bef74e687b879047a53c3c5bfe290` |
| Regenerated observations | `ed33eadc982a0505bb9370ed9e02a8cb795419b19f2120cab607d3a814412403` |
| Reviewer's year-boundary check | `849cb616efc7cfa7fba56345e946d3d1ca1aebf8c87e71bb2e93c1890855d97d` |
| Reviewer's caption inspection | `567861a9fa04717fab6a8c96f73b5065a5b5d9eacd9743991497def422c85123` |

Deductions are 3 points for ambiguous sub-day labels and 1 for clipped captions. This review is limited to OSS chart qualification. No historical commercial runtime, product build or Android device was exercised. All additional tests were placed in reviewer scratch.
