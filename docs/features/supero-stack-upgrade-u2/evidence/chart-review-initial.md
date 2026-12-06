# Independent chart qualification for issue #7

Reviewer session `/root/u2_chart_gate_review` examined commit `635fffd30ab4f16d7bc70af57f923ec642541b98` against the U2 comparison contract. Verdict **needs_revision**. The candidate passes the supplied 36 cases. I reproduced two additional failures and a tooltip readability defect. Keep product chart integration pending until the scratches are corrected and independently reviewed.

## Findings

1. **High, changed exercise data can leave stale selection visible.** At `lib/history_chart.dart:43`, invalidation considers only date, actual and goal. I tapped exercise index 2, retained all plotted coordinates and changed its set weight from 66 to 52. After the first frame the real provider had reset to −1 but the screen still displayed just the new index-2 row. After settling, the four-row list returned while the tooltip from the old selection remained visible. Apply a consistent data-change identity to both the plot and the detail consumer and render the full list during the pending reset. Include same-length replacement with changed sets in the regression. The independent test exited 1.
2. **Medium, year-scale histories lose date identity.** At `lib/history_chart.dart:250` every interval of a day or longer uses only month and day. A history from 2021-01-01 to 2027-01-01 produced four distinct positions but just two distinct Korean labels. They read 1월 1일, 1월 1일, 12월 31일, 12월 31일. The same formatter also labels a tap. Use localized year information when the visible domain crosses years. The independent test exited 1.
3. **Medium, light-theme tooltip is hard to read.** At `lib/history_chart.dart:417` the selected tooltip inherits its text color on an explicit card background. In the exact exercise-double-detail.png, crop x125–224/y46–60 contained 1095 background pixels of RGB(242,243,245) and 92 white glyph pixels. The contrast ratio is 1.11:1. Set a readable foreground consistent with the current theme and check dark and light rendered tooltips.
4. **Low, control captions in the verification images.** The two body card placements show solid blocks where on/off control captions belong. The compact close button shows hollow squares. The source actions and finder-driven interactions execute. Preserve readable control text in the final capture, including the extracted Material surface. Unrelated isolated sections of the screens can remain outside these comparisons.

## Verification

I exported the exact reviewed comparison directory into an independent scratch directory, verified every entry in SHA256SUMS, and materialized composition with `python3 tool/compose.py /Users/chanwook.lee/PJ/sdb_trainer-issue-7`. I used the named Flutter 3.50.2/Dart 3.14.2 toolchain, a PJ-scoped temporary/config directory and the OSS-only cache. `flutter pub get --offline --enforce-lockfile` succeeded. `flutter test --no-pub --reporter expanded test/comparison_test.dart` passed 36/36. A second `shasum -a 256 -c SHA256SUMS` matched all 20 entries, including all 12 captures and the JSON trace. I inspected the generator, captured screens, first-party Flutter sources and fl_chart marker drawing and checked the exact packaged MIT license.

The projection retains source chart containers, toggle actions, date/weight/goal inputs, gradient, four chart placements, real post-frame ChartIndexProvider, exercise set rows and route disposal. The fixture injects kg, synthetic exercises and set values, and stubs unrelated providers. Distinct points at 2/2/10 elapsed days appear at the expected relative positions. Both axes attain a 0.7 visible fraction after repeated interactions, and the pan extremes match both full-domain limits. Pinch, double tap and rectangle produce separately recorded results, including a post-zoom hit on the second exercise having the same date. The selected set of 66.0 × 6 and detail `1RM: 110.0/120.0kg` were visible. Empty, single, optional goal, both palettes, chart toggles and rectangle cancellation worked in the supplied cases. Code and renderer verified 5-unit line, source colors/stops, 6-by-6 marker geometry and the 3-unit border. Source rect fill/border colors and the bottom legends matched. Historical private widget internals and historical raster snapshots are outside the frozen input contract.

| Evidence | Raw SHA-256 |
|---|---|
| Frozen first-party comparison input | `7c365157336d977e05f23a4cda5d9e9c92cfd6b1c8a50c5547d562c0229c1d3a` |
| Candidate SHA256SUMS | `46661377c980bc22c6cc4ec6bb11f99b123cefd1ac22bbc31d8183774ba4d271` |
| Chart adapter | `8b92006ffe5806821339b59bdb09cb49ce3680e521394a82fc305957ddbf7450` |
| Generated composition | `fd860febc01ac92279016543af5009c3ebbf918822d0bcae8f2d2ef40ea49638` |
| Real chart index provider | `0fe1d654df5711764adb9d8e21ba13b9e16bef74e687b879047a53c3c5bfe290` |
| Independently regenerated observations | `0ce266215284602c6be92556329a5ea5e4ea4581f86390b707581ca43911ba50` |
| fl_chart MIT license | `7e49df776ee082bb160c96290e28d7834fd4b5df5d20212d5b3e411bcfe31d96` |
| Reviewer’s data-replacement check | `b25ed361dbfccb73338607fa768f52034152bc97cc857b4d3ecb0031cbdb619c` |
| Reviewer’s multi-year check | `bbeabb982ae759bd088ef5c95d4bddadeb936c29bfa0476f6a65d303b423e1d1` |

Score **85/100**. Deductions are 6 points for inconsistent reset, 4 for ambiguous year labels, 4 for unreadable tooltip and 1 for control-caption capture quality. The two additional cases live only in the disposable review directory. No reviewed artifact was edited. App dependency installation, product integration, device launches and release builds were outside this chart-only review.
