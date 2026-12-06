# 직접 의존성 레지스트리 조사

조회일: 2026-12-06. 각 링크는 공식 pub.dev/PyPI 메타데이터다. `latest`는 조사 시점 후보이며 설치·호환성·보안 검증을 뜻하지 않는다. 실제 구현 시작 시 안정 릴리스 여부, 배포일, yanked 여부와 전이 의존성을 다시 확인한다. 기존 선언과 lock 해석값은 구별한다. Flutter SDK JSON 조회는 HTTP 오류로 실패했으므로 패치 버전 고정은 미검증이다.

| Registry | Package | Current declaration | Latest candidate | Runtime constraint | Source |
|---|---|---|---|---|---|
| pub | tutorial | ^1.0.9 | 1.0.9 | {'sdk': '>=2.12.0 <3.0.0'} | [metadata](https://pub.dev/api/packages/tutorial) |
| pub | flutter_svg | ^2.2.4 | 2.5.1 | {'sdk': '^3.12.0', 'flutter': '>=3.44.0'} | [metadata](https://pub.dev/api/packages/flutter_svg) |
| pub | table_calendar | ^3.2.0 | 3.3.0 | {'sdk': '>=3.0.0 <4.0.0'} | [metadata](https://pub.dev/api/packages/table_calendar) |
| pub | intl | ^0.20.2 | 0.20.3 | {'sdk': '^3.9.0'} | [metadata](https://pub.dev/api/packages/intl) |
| pub | syncfusion_flutter_charts | ^32.2.9 | 35.2.15 | {'sdk': '^3.12.0', 'flutter': '>=3.44.0'} | [metadata](https://pub.dev/api/packages/syncfusion_flutter_charts) |
| pub | transition | ^2.0.2 | 2.0.2 | {'sdk': '>=2.12.0 <3.0.0', 'flutter': '>=1.20.0'} | [metadata](https://pub.dev/api/packages/transition) |
| pub | http | ^1.6.0 | 1.6.0 | {'sdk': '^3.4.0'} | [metadata](https://pub.dev/api/packages/http) |
| pub | provider | ^6.1.5+1 | 6.1.5+1 | {'sdk': '>=2.12.0 <4.0.0', 'flutter': '>=1.16.0'} | [metadata](https://pub.dev/api/packages/provider) |
| pub | flutter_secure_storage | ^10.0.0 | 11.2.0 | {'sdk': '>=3.8.0 <4.0.0', 'flutter': '>=3.19.0'} | [metadata](https://pub.dev/api/packages/flutter_secure_storage) |
| pub | fluttertoast | ^9.0.0 | 10.0.3 | {'sdk': '>=3.12.0 <4.0.0', 'flutter': '>=3.44.0'} | [metadata](https://pub.dev/api/packages/fluttertoast) |
| pub | dio | ^5.9.2 | 5.11.1 | {'sdk': '>=2.18.0 <4.0.0'} | [metadata](https://pub.dev/api/packages/dio) |
| pub | kakao_flutter_sdk | ^1.10.0 | 2.1.0 | {'sdk': '^3.9.0', 'flutter': '>=3.38.0'} | [metadata](https://pub.dev/api/packages/kakao_flutter_sdk) |
| pub | shared_preferences | ^2.5.4 | 2.5.6 | {'sdk': '^3.11.0', 'flutter': '>=3.41.0'} | [metadata](https://pub.dev/api/packages/shared_preferences) |
| pub | google_sign_in | ^7.2.0 | 7.2.0 | {'sdk': '^3.7.0', 'flutter': '>=3.29.0'} | [metadata](https://pub.dev/api/packages/google_sign_in) |
| pub | like_button | ^2.1.0 | 2.1.0 | {'sdk': '>=2.12.0 <3.0.0'} | [metadata](https://pub.dev/api/packages/like_button) |
| pub | image_picker | ^1.2.1 | 1.2.4 | {'sdk': '^3.11.0', 'flutter': '>=3.41.0'} | [metadata](https://pub.dev/api/packages/image_picker) |
| pub | vibration | ^3.1.8 | 3.3.0 | {'sdk': '^3.11.0', 'flutter': '>=3.41.0'} | [metadata](https://pub.dev/api/packages/vibration) |
| pub | flutter_keyboard_visibility | ^6.0.0 | 7.0.1 | {'sdk': '>=3.11.0 <4.0.0', 'flutter': '>=3.41.0'} | [metadata](https://pub.dev/api/packages/flutter_keyboard_visibility) |
| pub | flutter_slidable | ^4.0.3 | 5.2.0 | {'sdk': '^3.13.0', 'flutter': '>=3.47.0'} | [metadata](https://pub.dev/api/packages/flutter_slidable) |
| pub | expandable | ^5.0.1 | 5.0.1 | {'sdk': '>=2.12.0 < 3.0.0', 'flutter': '>= 2.0.0'} | [metadata](https://pub.dev/api/packages/expandable) |
| pub | launch_review | ^3.0.1 | 3.0.1 | {'sdk': '>=2.12.0 <3.0.0', 'flutter': '>=1.20.0'} | [metadata](https://pub.dev/api/packages/launch_review) |
| pub | step_progress_indicator | ^1.0.2 | 1.0.2 | {'sdk': '>=2.12.1 <3.0.0'} | [metadata](https://pub.dev/api/packages/step_progress_indicator) |
| pub | firebase_messaging | ^16.1.2 | 17.1.0 | {'sdk': '^3.12.0', 'flutter': '>=3.44.0'} | [metadata](https://pub.dev/api/packages/firebase_messaging) |
| pub | firebase_core | ^4.5.0 | 5.2.0 | {'sdk': '^3.12.0', 'flutter': '>=3.44.0'} | [metadata](https://pub.dev/api/packages/firebase_core) |
| pub | flutter_local_notifications | ^21.0.0 | 23.0.4 | {'sdk': '^3.12.0', 'flutter': '>=3.44.0'} | [metadata](https://pub.dev/api/packages/flutter_local_notifications) |
| pub | cached_network_image | ^3.4.1 | 4.1.1 | {'sdk': '^3.12.0', 'flutter': '>=3.44.0'} | [metadata](https://pub.dev/api/packages/cached_network_image) |
| pub | smooth_page_indicator | ^2.0.1 | 3.0.0 | {'sdk': '>=3.0.0 <4.0.0'} | [metadata](https://pub.dev/api/packages/smooth_page_indicator) |
| pub | just_the_tooltip | ^0.0.12 | 0.0.12 | {'sdk': '>=2.17.0 <3.0.0'} | [metadata](https://pub.dev/api/packages/just_the_tooltip) |
| pub | chips_choice | ^3.0.1 | 3.0.1 | {'sdk': '>=2.14.0 <3.0.0', 'flutter': '>=2.0.0'} | [metadata](https://pub.dev/api/packages/chips_choice) |
| pub | percent_indicator | ^4.2.5 | 4.2.5 | {'sdk': '>=2.12.0 <4.0.0', 'flutter': '>=2.12.0'} | [metadata](https://pub.dev/api/packages/percent_indicator) |
| pub | circular_countdown_timer | ^0.2.4 | 0.2.4 | {'sdk': '>=3.4.4 <4.0.0', 'flutter': '>=1.17.0'} | [metadata](https://pub.dev/api/packages/circular_countdown_timer) |
| pub | confetti | ^0.8.0 | 0.8.0 | {'sdk': '>=2.17.0 <4.0.0', 'flutter': '>=3.0.0'} | [metadata](https://pub.dev/api/packages/confetti) |
| pub | sign_in_with_apple | ^7.0.1 | 8.2.0 | {'sdk': '^3.12.0', 'flutter': '>=3.44.0'} | [metadata](https://pub.dev/api/packages/sign_in_with_apple) |
| pub | firebase_auth | ^6.2.0 | 7.1.0 | {'sdk': '^3.12.0', 'flutter': '>=3.44.0'} | [metadata](https://pub.dev/api/packages/firebase_auth) |
| pub | firebase_analytics | ^12.1.3 | 13.1.0 | {'sdk': '^3.12.0', 'flutter': '>=3.44.0'} | [metadata](https://pub.dev/api/packages/firebase_analytics) |
| pub | custom_sliding_segmented_control | ^1.8.5 | 2.0.0 | {'sdk': '>=3.12.0 <4.0.0', 'flutter': '>=3.44.0'} | [metadata](https://pub.dev/api/packages/custom_sliding_segmented_control) |
| pub | flutter_email_sender | ^8.0.0 | 11.2.0 | {'sdk': '^3.12.0', 'flutter': '>=3.44.0'} | [metadata](https://pub.dev/api/packages/flutter_email_sender) |
| pub | device_info_plus | ^12.3.0 | 13.3.0 | {'sdk': '>=3.10.0 <4.0.0', 'flutter': '>=3.38.1'} | [metadata](https://pub.dev/api/packages/device_info_plus) |
| pub | package_info_plus | ^9.0.0 | 10.2.2 | {'sdk': '>=3.10.0 <4.0.0', 'flutter': '>=3.38.1'} | [metadata](https://pub.dev/api/packages/package_info_plus) |
| pub | share_plus | ^12.0.1 | 13.3.1 | {'sdk': '>=3.10.0 <4.0.0', 'flutter': '>=3.38.1'} | [metadata](https://pub.dev/api/packages/share_plus) |
| pub | in_app_review | ^2.0.11 | 2.0.12 | {'sdk': '>=2.12.0 <4.0.0', 'flutter': '>=2.0.0'} | [metadata](https://pub.dev/api/packages/in_app_review) |
| pub | image | ^4.8.0 | 4.13.1 | {'sdk': '^3.0.0'} | [metadata](https://pub.dev/api/packages/image) |
| pub | typicons_flutter | ^0.5.0 | 0.5.0 | {'sdk': '>=2.12.0 <3.0.0'} | [metadata](https://pub.dev/api/packages/typicons_flutter) |
| pub | google_mobile_ads | ^7.0.0 | 9.2.0 | {'sdk': '>=3.10.0 <4.0.0', 'flutter': '>=3.38.1'} | [metadata](https://pub.dev/api/packages/google_mobile_ads) |
| pub | zoom_pinch_overlay | ^1.4.3 | 1.4.3 | {'sdk': '>=2.12.0 <4.0.0'} | [metadata](https://pub.dev/api/packages/zoom_pinch_overlay) |
| pub | permission_handler | ^12.0.1 | 13.0.2 | {'sdk': '^3.6.0', 'flutter': '>=3.24.0'} | [metadata](https://pub.dev/api/packages/permission_handler) |
| pub | flutter_cache_manager | ^3.4.1 | 3.5.0 | {'sdk': '>=3.8.0 <4.0.0'} | [metadata](https://pub.dev/api/packages/flutter_cache_manager) |
| pub | html_editor_enhanced | ^2.7.1 | 2.7.1 | {'sdk': '>=3.0.0 <4.0.0', 'flutter': '>=3.0.0'} | [metadata](https://pub.dev/api/packages/html_editor_enhanced) |
| pub | html | ^0.15.6 | 0.15.7 | {'sdk': '^3.6.0'} | [metadata](https://pub.dev/api/packages/html) |
| pub | url_launcher | ^6.3.2 | 6.3.3 | {'sdk': '^3.11.0', 'flutter': '>=3.41.0'} | [metadata](https://pub.dev/api/packages/url_launcher) |
| pub | flutter_flip_card | ^0.0.6 | 1.1.1 | {'sdk': '>=3.4.0 <4.0.0', 'flutter': '>=3.22.0'} | [metadata](https://pub.dev/api/packages/flutter_flip_card) |
| pub | carousel_slider | ^5.1.2 | 5.1.2 | {'sdk': '>=2.12.0 <4.0.0'} | [metadata](https://pub.dev/api/packages/carousel_slider) |
| pub | flutter_lints | ^6.0.0 | 6.0.0 | {'sdk': '^3.8.0'} | [metadata](https://pub.dev/api/packages/flutter_lints) |
| pypi | alembic | ==1.14.1 | 1.20.1 | >=3.10 | [metadata](https://pypi.org/pypi/alembic/json) |
| pypi | Authlib | ==1.6.0 | 1.9.11 | >=3.10 | [metadata](https://pypi.org/pypi/Authlib/json) |
| pypi | fastapi | ==0.115.12 | 0.165.2 | >=3.11 | [metadata](https://pypi.org/pypi/fastapi/json) |
| pypi | pydantic | >=1.10,<2.0 | 2.14.4 | >=3.10 | [metadata](https://pypi.org/pypi/pydantic/json) |
| pypi | celery | ==5.5.1 | 5.7.0 | >=3.10 | [metadata](https://pypi.org/pypi/celery/json) |
| pypi | redis | ==5.2.1 | 8.2.0 | >=3.11 | [metadata](https://pypi.org/pypi/redis/json) |
| pypi | httpx | ==0.28.1 | 0.29.0 | >=3.10 | [metadata](https://pypi.org/pypi/httpx/json) |
| pypi | ipython | ==9.1.0 | 9.19.1 | >=3.11 | [metadata](https://pypi.org/pypi/ipython/json) |
| pypi | itsdangerous | ==2.2.0 | 2.2.0 | >=3.8 | [metadata](https://pypi.org/pypi/itsdangerous/json) |
| pypi | Jinja2 | ==3.1.6 | 3.1.6 | >=3.7 | [metadata](https://pypi.org/pypi/Jinja2/json) |
| pypi | pytest | ==8.3.5 | 9.2.0 | >=3.10 | [metadata](https://pypi.org/pypi/pytest/json) |
| pypi | requests | ==2.32.3 | 2.34.2 | >=3.10 | [metadata](https://pypi.org/pypi/requests/json) |
| pypi | SQLAlchemy | ==2.0.40 | 2.1.10 | >=3.11 | [metadata](https://pypi.org/pypi/SQLAlchemy/json) |
| pypi | uvicorn | ==0.34.0 | 0.55.0 | >=3.11 | [metadata](https://pypi.org/pypi/uvicorn/json) |
| pypi | passlib | ==1.7.4 | 1.9.6 | >=3.9 | [metadata](https://pypi.org/pypi/passlib/json) |
| pypi | bcrypt | ==4.3.0 | 5.1.0 | >=3.9 | [metadata](https://pypi.org/pypi/bcrypt/json) |
| pypi | sqlalchemy-utils | ==0.41.2 | 0.43.0 | >=3.10 | [metadata](https://pypi.org/pypi/sqlalchemy-utils/json) |
| pypi | python-multipart | ==0.0.20 | 0.0.34 | >=3.11 | [metadata](https://pypi.org/pypi/python-multipart/json) |
| pypi | PyJWT | ==2.10.1 | 2.15.1 | >=3.9 | [metadata](https://pypi.org/pypi/PyJWT/json) |
| pypi | pytz | ==2025.2 | 2026.6 | None | [metadata](https://pypi.org/pypi/pytz/json) |
| pypi | aiofiles | ==24.1.0 | 25.1.0 | >=3.9 | [metadata](https://pypi.org/pypi/aiofiles/json) |
| pypi | Pillow | ==11.1.0 | 13.0.0 | >=3.11 | [metadata](https://pypi.org/pypi/Pillow/json) |
| pypi | psycopg2 | ==2.9.10 | 2.9.13 | >=3.10 | [metadata](https://pypi.org/pypi/psycopg2/json) |
| pypi | twilio | ==9.4.6 | 9.14.0 | >=3.7.0 | [metadata](https://pypi.org/pypi/twilio/json) |
| pypi | sqlakeyset | ==2.0.1716332987 | 2.0.1796008381 | >=3.9 | [metadata](https://pypi.org/pypi/sqlakeyset/json) |
| pypi | firebase_admin | ==6.7.0 | 7.8.0 | >=3.10 | [metadata](https://pypi.org/pypi/firebase_admin/json) |

## 보조 데이터 경로 (앱/서버의 79개 직접 선언과 별도)

| Package | 현재 상태 | 최신 후보 | Python constraint | 정적 근거 | 처리 책임 |
|---|---|---|---|---|---|
| pandas | 관리 manifest/lock 없음 | 3.1.2 | >=3.11 | parse_history.py:1,3 및 dataparse.ipynb imports | U0: 정적 inventory·앱/서버 결합 확인 및 UNKNOWN/근거/해소 조건을 U9에 인계. 결합이 없으면 보조 경로만 BLOCKED로 두고 앱·서버 U0/후속 검증은 진행. 보조 실행/완료 및 U9 전체 완료 전에는 실제 실행 계약·환경·pins·합성 회귀 또는 비사용 근거+명시적 제외 승인 필요. [공식 metadata](https://pypi.org/pypi/pandas/json) |

json은 Python 표준 라이브러리로 별도 패키지 업그레이드 대상이 아니다. notebook 실행 도구/Jupyter의 실제 환경은 미확인이다. scripts/package-lock.json은 packages={}인 빈 lock이며 npm 직접 의존성은 발견되지 않았다. notebook 실행 도구의 사용 경로·소유자·실행환경은 미확인이다. U0 담당자가 정적으로 조사해 확인 사실 또는 UNKNOWN/근거/해소 조건으로 기록하고 U9에 인계한다. 앱·서버와 결합이 없으면 보조 미확인은 전역 U0 중단 사유가 아니며, 보조 실행과 U9 전체 완료 전에는 실제 환경·pins·합성 회귀 또는 명시적 제외 결정을 해소해야 한다. 이번 조사에서는 CSV/notebook 실행이나 npm install을 하지 않았다.

## Current U0 conditional candidate judgment (operator recovery)

The79 original declarations and registry snapshot above remain source observations, not installed-version or entitlement claims. Current rechecked candidates and selected graphs are in ../supero-stack-upgrade-u0/freeze-status.md and evidence/freeze-v3. Operator decision E-U0-HTTPX-001 explicitly retains publishedHTTPX0.28.1 for intermediate Python3.15.2/FirebaseAdmin7.8.0 qualification, with latestHTTPX0.29.0 blocked and U9 whole-latest completion withheld until published compatibility or separate final decision. Other25 Python direct targets remain checked latest;104-distribution compatibility image/pipcheck and exact metadata are independently verified. This is no dependency override or unreleasedSDK choice.

Mobile replacements are conditional plans (editor WebView/local Summernote+jQuery+migrate and retired launch_review/store behavior), not applied app changes or native qualification. Syncfusion Charts/Core license judgment is CONDITIONAL/RIGHTS UNVERIFIED; no evaluation/use right is granted. Further evaluation/use/U2 implementation requires applicable verified rights or independently qualified equivalentOSS; affecteduse and U9final remain blocked. See httpx-operator-decision.md/json and editor-handoff.md for exact scope/expiry/behavior obligations. The12 empty native wrappers are traced to exact selected implementations/FFI evidence; actualnativebuild/support-floor/device qualifications stay U2/U3/U4.
