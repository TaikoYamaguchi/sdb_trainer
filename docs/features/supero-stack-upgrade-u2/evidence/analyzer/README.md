# Android upgrade analyzer comparison

The default Flutter 3.50.2 analyzer returned 1. The candidate has 2,541 diagnostics. The comparator pairs each with a distinct diagnostic on the controlled U1 source, by file, statement or filename rule, severity, analyzer rule and cause. The compressed logs and mapping preserve both sets of locations. The first comparison reused six WillPopScope diagnostics across two messages each. The one-to-one check exposed those additional notices. The candidate migrates those callers to the current back-navigation API.

The reference uses U1 commit b1f1add7, the documented floor Flutter 3.38.1 at b45fa18946ecc2d9b4009952c636ba7e2ffbb787, and Dart 3.10.0. The operator prohibited downloading commercial chart packages. The controlled projection excludes those packages, uses synthetic provider configuration and otherwise retains the historical first-party lib sources. Its 2,904 diagnostics include unresolved commercial chart symbols. The historical app's exact installed SDK is unknown. On the floor SDK the historical lock could not be enforced. The included floor control manifest and lock select the four resolutions tied to that SDK. They are characters 1.4.0, matcher 0.12.17, material_color_utilities 0.11.1 and test_api 0.7.7. The candidate uses Flutter 3.50.2 at 7ba05ddf9b7af365a5d690bd7c42718d74a17a75, Dart 3.14.2 and its enforced tracked lock.

To compare the frozen outputs, supply the controlled historical app source directory and the candidate flutter directory. Both must contain their lib directory. The mapping includes prior and current line and column numbers. Matching consumes the prior occurrence. Unmatched diagnostics cause exit 1. The default analyzer used the repository's lint rules. Flutter also automatically excluded build and platform directories in its disposable analyzer setup.

```sh
python3 compare.py "$FLOOR_APP" "$CANDIDATE_APP" floor.log.gz candidate.log.gz replay.json.gz
```
