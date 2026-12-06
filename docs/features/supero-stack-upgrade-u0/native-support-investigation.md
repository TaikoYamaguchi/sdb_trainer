# Historical native investigation (before v3 qualification)

This report is preserved historical evidence. Its old unresolved combinations/claims are superseded for current candidate status by freeze-status.md, httpx-operator-decision.md and evidence/freeze-v3/native-delegate-closure.json. Its original static observations and earlier failures are not retroactively approved or erased. Actual native/device qualification remains pending in U2/U3/U4.

# Native support investigation — incomplete freeze

Metadata source: official pub.dev current latest payloads in freeze-investigation.json; raw response SHA256 retained there. This is a declaration matrix, not proof of native compilation or a selected supported toolchain. No manifest/lock was upgraded.

| Direct package | Candidate | Dart / Flutter requirement | Declared plugin platforms | Native minimum / compatibility |
|---|---|---|---|---|
| tutorial | 1.0.9 | >=2.12.0 <3.0.0 / unspecified | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| flutter_svg | 2.5.1 | ^3.12.0 / >=3.44.0 | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| table_calendar | 3.3.0 | >=3.0.0 <4.0.0 / unspecified | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| intl | 0.20.3 | ^3.9.0 / unspecified | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| syncfusion_flutter_charts | 35.2.15 | ^3.12.0 / >=3.44.0 | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| transition | 2.0.2 | >=2.12.0 <3.0.0 / >=1.20.0 | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| http | 1.6.0 | ^3.4.0 / unspecified | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| provider | 6.1.5+1 | >=2.12.0 <4.0.0 / >=1.16.0 | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| flutter_secure_storage | 11.2.0 | >=3.8.0 <4.0.0 / >=3.19.0 | ios, web, linux, macos, android, windows | UNVERIFIED; full latest resolution failed |
| fluttertoast | 10.0.3 | >=3.12.0 <4.0.0 / >=3.44.0 | ios, web, android | UNVERIFIED; full latest resolution failed |
| dio | 5.11.1 | >=2.18.0 <4.0.0 / unspecified | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| kakao_flutter_sdk | 2.1.0 | ^3.9.0 / >=3.38.0 | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| shared_preferences | 2.5.6 | ^3.11.0 / >=3.41.0 | ios, web, linux, macos, android, windows | UNVERIFIED; full latest resolution failed |
| google_sign_in | 7.2.0 | ^3.7.0 / >=3.29.0 | ios, web, macos, android | UNVERIFIED; full latest resolution failed |
| like_button | 2.1.0 | >=2.12.0 <3.0.0 / unspecified | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| image_picker | 1.2.4 | ^3.11.0 / >=3.41.0 | ios, web, linux, macos, android, windows | UNVERIFIED; full latest resolution failed |
| vibration | 3.3.0 | ^3.11.0 / >=3.41.0 | ios, android | UNVERIFIED; full latest resolution failed |
| flutter_keyboard_visibility | 7.0.1 | >=3.11.0 <4.0.0 / >=3.41.0 | ios, web, linux, macos, android, windows | UNVERIFIED; full latest resolution failed |
| flutter_slidable | 5.2.0 | ^3.13.0 / >=3.47.0 | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| expandable | 5.0.1 | >=2.12.0 < 3.0.0 / >= 2.0.0 | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| launch_review | 3.0.1 | >=2.12.0 <3.0.0 / >=1.20.0 | ios, android | UNVERIFIED; full latest resolution failed |
| step_progress_indicator | 1.0.2 | >=2.12.1 <3.0.0 / unspecified | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| firebase_messaging | 17.1.0 | ^3.12.0 / >=3.44.0 | ios, web, macos, android | UNVERIFIED; full latest resolution failed |
| firebase_core | 5.2.0 | ^3.12.0 / >=3.44.0 | ios, web, macos, android, windows | UNVERIFIED; full latest resolution failed |
| flutter_local_notifications | 23.0.4 | ^3.12.0 / >=3.44.0 | ios, web, linux, macos, android, windows | UNVERIFIED; full latest resolution failed |
| cached_network_image | 4.1.1 | ^3.12.0 / >=3.44.0 | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| smooth_page_indicator | 3.0.0 | >=3.0.0 <4.0.0 / unspecified | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| just_the_tooltip | 0.0.12 | >=2.17.0 <3.0.0 / unspecified | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| chips_choice | 3.0.1 | >=2.14.0 <3.0.0 / >=2.0.0 | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| percent_indicator | 4.2.5 | >=2.12.0 <4.0.0 / >=2.12.0 | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| circular_countdown_timer | 0.2.4 | >=3.4.4 <4.0.0 / >=1.17.0 | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| confetti | 0.8.0 | >=2.17.0 <4.0.0 / >=3.0.0 | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| sign_in_with_apple | 8.2.0 | ^3.12.0 / >=3.44.0 | ios, web, macos, android | UNVERIFIED; full latest resolution failed |
| firebase_auth | 7.1.0 | ^3.12.0 / >=3.44.0 | ios, web, macos, android, windows | UNVERIFIED; full latest resolution failed |
| firebase_analytics | 13.1.0 | ^3.12.0 / >=3.44.0 | ios, web, macos, android | UNVERIFIED; full latest resolution failed |
| custom_sliding_segmented_control | 2.0.0 | >=3.12.0 <4.0.0 / >=3.44.0 | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| flutter_email_sender | 11.2.0 | ^3.12.0 / >=3.44.0 | ios, web, linux, macos, android, windows | UNVERIFIED; full latest resolution failed |
| device_info_plus | 13.3.0 | >=3.10.0 <4.0.0 / >=3.38.1 | ios, web, linux, macos, android, windows | UNVERIFIED; full latest resolution failed |
| package_info_plus | 10.2.2 | >=3.10.0 <4.0.0 / >=3.38.1 | ios, web, linux, macos, android, windows | UNVERIFIED; full latest resolution failed |
| share_plus | 13.3.1 | >=3.10.0 <4.0.0 / >=3.38.1 | ios, web, linux, macos, android, windows | UNVERIFIED; full latest resolution failed |
| in_app_review | 2.0.12 | >=2.12.0 <4.0.0 / >=2.0.0 | ios, macos, android | UNVERIFIED; full latest resolution failed |
| image | 4.13.1 | ^3.0.0 / unspecified | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| typicons_flutter | 0.5.0 | >=2.12.0 <3.0.0 / unspecified | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| google_mobile_ads | 9.2.0 | >=3.10.0 <4.0.0 / >=3.38.1 | ios, android | UNVERIFIED; full latest resolution failed |
| zoom_pinch_overlay | 1.4.3 | >=2.12.0 <4.0.0 / unspecified | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| permission_handler | 13.0.2 | ^3.6.0 / >=3.24.0 | ios, web, android, windows | UNVERIFIED; full latest resolution failed |
| flutter_cache_manager | 3.5.0 | >=3.8.0 <4.0.0 / unspecified | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| html_editor_enhanced | 2.7.1 | >=3.0.0 <4.0.0 / >=3.0.0 | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| html | 0.15.7 | ^3.6.0 / unspecified | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| url_launcher | 6.3.3 | ^3.11.0 / >=3.41.0 | ios, web, linux, macos, android, windows | UNVERIFIED; full latest resolution failed |
| flutter_flip_card | 1.1.1 | >=3.4.0 <4.0.0 / >=3.22.0 | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| carousel_slider | 5.1.2 | >=2.12.0 <4.0.0 / unspecified | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |
| flutter_lints | 6.0.0 | ^3.8.0 / unspecified | No direct declaration; inspect transitive plugins | UNVERIFIED; full latest resolution failed |

Observed SDK: Flutter3.50.2 git7ba05ddf9b7af365a5d690bd7c42718d74a17a75, Dart3.14.2. Official SDK template defaults (not a selected verified combination): Gradle9.5.0 / AGP9.3.1 / Kotlin2.4.20, from packages/flutter_tools/lib/src/android/gradle_utils.dart in that exact checkout. JDK choice/compatibility remains pending. No Java runtime, full Xcode or pod executable was available in the inspected shell; no signing/account/toolchain installer was used. xcodebuild -version failed because only CommandLineTools is selected.

Latest-only solver blockers: html_editor_enhanced2.7.1 requires flutter_keyboard_visibility^6.0.0 versus latest7.0.1. An explicitly marked alternative holding visibility6.0.0 then failed because the editor/file_picker10 chain requires win32^5.9.0 versus latest device_info_plus13.3.0 requiring win32^6.0.1. Neither latest target was silently downgraded in repository manifests. Baseline constraints resolve in scratch with seven lock changes; enforce-lockfile failed. tutorial Dart<3 metadata alone was not treated as an incompatibility because the actual baseline solver succeeded.

U0 exit remains BLOCKED: no compatible all-latest direct/transitive/native freeze, no approved exception/replacement, no selected verified JDK/Xcode/Pods combination or license/advisory clearance. SDK bootstrap success and image metadata do not close these gaps. Resume needs an explicit compatible-target decision plus actual resolution/support verification; never infer mobile build success from this table.
