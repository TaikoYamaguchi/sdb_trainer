# OSS chart comparison for issue #7

This scratch candidate replaces the four commercial chart instances in a projection of the previous application. It uses Flutter 3.50.2 at `7ba05ddf9b7af365a5d690bd7c42718d74a17a75`, Dart 3.14.2 and fl_chart 1.3.2. The fl_chart archive SHA-256 is `19e4b58179f77b0858ddb9f2db321394e466cba7b2b918b0af7abd79754a1de9`. Its MIT notice is included.

Run from a scratch copy of this directory under PJ. Set `REPO` to the registered issue worktree. Use the named SDK and a pub cache containing only the OSS comparison dependencies.

```sh
python3 tool/compose.py "$REPO"
flutter --version
flutter pub get --enforce-lockfile
flutter test --no-pub --reporter expanded test/comparison_test.dart
shasum -a 256 lib/composition.dart lib/chart_index.dart
```

The author replay used `flutter pub get --offline` and `flutter pub get --offline --enforce-lockfile`. The run on macOS arm64 passed 42 widget cases. `SHA256SUMS` covers the tested inputs and captured outputs. A replay can compare them with `shasum -a 256 -c SHA256SUMS` on the same renderer. The regenerated composition hashes to `0a91667e079033349155a35a561792f35a33a91cf4eef999d850333f82dd1d2f`. The unmodified provider hashes to `0fe1d654df5711764adb9d8e21ba13b9e16bef74e687b879047a53c3c5bfe290`.

## First-party composition and isolation

The generator reads named blobs from `b1f1add7ec9d9ba1fe2ed5b77975696b34427f3f` and checks the six chart-reference source hashes. It keeps the WeightCard carousel geometry, the statistics weight widget in a PageView, the statistics chart dialog with its close action, and the exercise chart, post-frame provider, detail, sets and 1RM rendering. The source provides chart heights, gradient stops and colors, body controls and SVG. The scratch app supplies synthetic rows, kg, set weights/repetitions and the app font. It substitutes empty unrelated calendar/list sections, an isolated route and test user settings for online providers, and synthetic dialog status text for the weight submission alert. The newer segmented-control package needs a transparent material_ui surface and width-constrained segments inside the original 100-unit slot. The candidates and captures contain no provider calls or commercial chart code.

## Results against the frozen inputs

The exercise plot initially covers days −0.35 to 10.35 and values 72 to 123.36. The two January 3 points share x = 136 with distinct heights. The two-day and eight-day gaps measure 80 and 320 logical pixels. The bottom legend toggles either line. The actual series uses a 5-unit stroke, top-right to bottom-left gradient, stops 0/0.4/0.6/1 and 6-by-6 markers with a 3-unit border. The goal color follows the placement. Light/Korean and dark/English images and tick positions are in [traces](traces).

Pinch, double tap and selection rectangle are measured separately on all four placements. The denominator includes the full plotted padding. In the exercise double-tap sequence both visible fractions go from 1 through 0.8 to 0.7. Pinch and the small rectangle also reach 0.7 on both axes. Pan reaches both domain boundaries. The Korean exercise date labels change from three-day to two-day intervals. The grey body and white exercise selection rectangles have a red 2-unit border. Cancel clears the rectangle and preserves the viewport. After a post-zoom hit the provider selects original index 2 and the detail shows January 3, set 66.0 × 6 and `1RM: 110.0/120.0kg`. Popping and reopening the route restores the four rows. The machine-readable [observations](traces/observations.json) use the OSS LineChart render inputs and coordinates of the mounted widgets.

Missing goals and selection reset after replacing data are new robustness behavior. The original body JSON mapper and chart force a goal, and the old exercise detail calls `toStringAsFixed` on it. The candidate leaves a gap in the goal series, retains the actual value and displays an em dash for a missing exercise goal. Original disposal schedules a reset. The candidate also resets on dataset replacement and guards a stale index during the post-frame transition.

The comparison uses the first-party fixtures and public API semantics at the pinned revision. It measures the OSS candidate’s intervals, pan bounds and per-gesture fractions. No previous chart binary was run. Exact legacy tick strings, gesture interpolation, private rectangle/pinch calculations and raster output are unobserved. This package covers chart qualification only.

## Earlier runs

The first suite passed 14/32 with bridge, layout and interaction failures. A theme-fixture attempt failed 32/32 when scaling unset font sizes. The next run passed 14/32 and exposed the updated control width, ambiguous text and chart/ancestor pan arbitration. After fixing those paths 32/32 passed. Four pointer-cancel regressions and a readable font capture produced the final 36-case run.

The first independent review reproduced the original 36 cases and found a stale tooltip after a set-only replacement, ambiguous year labels and unreadable tooltip/control text. The revised suite exercises the first frame and settled state for changed sets, localized minute/year ticks, and tooltip contrast in both themes. The two tooltip images include the selected values and surrounding data. The projection supplies the loaded Korean typeface to the inherited control text and includes the bundled Material icon font.

The second independent review reproduced the 41 cases. It identified clipped segmented-control captions and ambiguous sub-day ticks across New Year. The final comparison includes glyph bounds for both on/off captions and a cross-year half-hour body history.
