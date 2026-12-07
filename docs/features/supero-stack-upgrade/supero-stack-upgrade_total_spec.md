# Supero 전체 스택 업그레이드 명세

## Scope / Use Case Alignment

사용자는 오래된 Supero의 Flutter 앱과 서버를 최신 안정 버전으로 갱신할 수 있는지 조사하고 엄격한 검증 계획을 PR로 검토하려 한다. 이 PR은 **계획 문서와 PlaySpec 기록만** 제출한다. 코드, manifests, lockfiles, Docker 이미지, 스크립트, DB, 런타임을 변경하지 않는다. 실제 업그레이드·배포·병합은 별도 작업이다. PlaySpec `total-plan` task `supero`를 사용하며 구현 태스크는 생성하지 않는다.

판정: 업그레이드 경로를 설계할 수 있으나 **호환성 검증 전에는 전체 최신 버전 조합의 작동을 보장할 수 없다**. 특히 Pydantic v2 전환, Android 빌드 체인 교체, DB 메이저 업그레이드가 필요하다. 최신 후보와 검증된 배포 버전을 혼동하지 않는다. 후보 전체를 동시에 올리는 방식은 승인하지 않는다.

조사 기준: 2026-12-06, `origin/master` = `25163b2a`. 전체 범위는 `sdb_trainer`이며 `supero_data_hub`는 데이터 분석 보조 디렉터리다. 추적된 `package.json`은 없으므로 Next.js 업그레이드는 해당하지 않는다. CORS의 localhost:3000 또는 낡은 frontend 테스트 명령은 Next.js가 있다는 증거가 아니다.

## Current Implementation Summary / Current Architecture

확인된 구성 연결: `flutter/lib/main.dart` → MultiProvider → `flutter/lib/repository/` → Nginx → FastAPI routers → SQLAlchemy/PostgreSQL. Redis/Celery는 비동기 작업, Firebase는 앱 초기화와 메시징에 연결된다. ELK는 Compose의 로그 수집 구성이다. 이 연결은 파일에서 확인했으며 실행 검증은 하지 않았다.

## Structured evidence / Verified Behavior and Constraints

| Artifact / field | 확인한 값 | 처리 및 영향 |
|---|---|---|
| flutter/pubspec.yaml / environment.sdk | >=3.3.0 <4.0.0 | 선언 범위일 뿐 설치 SDK 버전 아님 |
| flutter/pubspec.lock / sdks | Dart >=3.10.0 <4.0.0; Flutter >=3.38.1 | manifest보다 강한 하한; 실제 재현 빌드 필요 |
| flutter/pubspec.yaml / google_sign_in | ^7.2.0 | login.dart의 생성자/signIn/currentUser 경로와 API 불일치 가능성; 컴파일로 판정 |
| flutter/android/build.gradle | AGP 7.2.0, Kotlin 1.8.21, Google services 4.3.13, jcenter() | 현대 plugins DSL/저장소/빌드 조합 검토 |
| flutter/android/gradle/wrapper/gradle-wrapper.properties | Gradle 7.5.1 | AGP/JDK/Kotlin과 하나의 호환 조합으로 교체 |
| flutter/android/app/build.gradle | compileSdk 34, minSdk 23, Java/Kotlin 1.8, targetSdk flutter.targetSdkVersion | 고정 compileSdk와 위임 targetSdk를 별도 검증 |
| flutter/ios/Podfile 및 Runner.xcodeproj | iOS 13.0 vs 일부 12.0 | 모든 build configuration과 플러그인 최소 요구조건 일치 필요 |
| backend/Dockerfile | python:3.11 | 실행 컨테이너 선언; 추적된 Python 3.8 .venv와 별개 |
| backend/requirements.txt | FastAPI 0.115.12; Pydantic >=1.10,<2.0; SQLAlchemy 2.0.40; Celery 5.5.1 | Pydantic v2와 ORM/worker 호환성 별도 단계 |
| backend/app/db/schemas.py / Config | orm_mode = True 반복 사용 | v2 from_attributes/검증·직렬화 차이를 계약 테스트로 판정 |
| docker-compose.yml / images | nginx:1.17; postgres:12; redis·dpage/pgadmin4 무태그; ELK 8.14.3 arm64v8 | 실제 런타임 버전 미확인; 명시 버전·digest·아키텍처 검증 |
| backend/app/main.py | import 시 metadata.create_all; /api/v1 응답 hello from Backend | import만 해도 DB 접근 가능; 단순 import 검사도 격리 필요 |
| backend/conftest.py | session autouse DB 생성/종료 시 drop; 기본 URL에 _test 추가 | 기존 DB에서 테스트 금지; 테스트 DB·세션 격리를 먼저 검증 |
| backend/app/tests/test_main.py | Hello World 기대 | 현재 엔트리 응답과 불일치; baseline 실패 예상, 실행으로 확인 필요 |
| scripts/test.sh | compose frontend test | Compose에 frontend 없음; 보조/낡은 경로로 분류 |
| git tracked files | .github CI 없음, flutter/test 없음; backend/.venv 파일 6104개 | 테스트 공백과 환경 오염 위험; 보조 라이브러리 테스트를 앱 테스트로 집계 금지 |

## 최신 안정 버전 후보와 근거

직접 Dart 의존성 53개 및 Python 의존성 26개를 공식 레지스트리에서 조회했다. 별도로 보조 데이터 경로의 unmanaged pandas 직접 사용을 정적으로 확인하고 공식 PyPI 최신 후보를 auxiliary_packages에 기록했다. 79는 앱/서버 manifest 선언 개수이며 보조 pandas는 별도 1개다. 전체 현재 선언/최신 후보/SDK 요구조건/출처는 [dependency-inventory.md](dependency-inventory.md), 원자료는 [registry-snapshot.json](registry-snapshot.json)에 보관한다. 이 숫자는 flutter_lints를 포함하며 Flutter SDK 자체는 제외한다. SDK JSON 조회 실패는 원자료에 남겼다. 레지스트리 후보는 호환 조합이나 보안 승인 결과가 아니다.

| 구성 | 조사 시점 방향 | 확정 조건 / 공식 출처 |
|---|---|---|
| Flutter / Dart | Flutter 3.50 계열 / Dart 3.14 계열 | [공식 발표](https://flutter.dev/blog/whats-new-in-flutter-3-50), [archive](https://docs.flutter.dev/install/archive); exact patch/hash 조회 미완료, 구현 전 확정 필수 |
| Android | 최신 Flutter template에 맞는 AGP/Gradle/JDK/Kotlin 묶음 | [Flutter 최소 버전 가이드](https://docs.flutter.dev/release/breaking-changes/android-build-tool-minimum-versions), [plugins DSL](https://docs.flutter.dev/release/breaking-changes/flutter-gradle-plugin-apply); 플러그인 전체 호환성 전에는 숫자만 최신으로 강제하지 않음 |
| iOS | 선택 SDK가 지원하는 최신 Xcode와 플러그인 요구 iOS 하한 | [지원 플랫폼](https://docs.flutter.dev/reference/supported-platforms); 기기 지원 축소는 영향과 대안을 명시해 별도 결정 |
| Python | 3.15 계열 후보 | [공식 다운로드](https://www.python.org/downloads/); psycopg2/Pillow/bcrypt 등 wheel 및 Celery 지원 확인, 불가 시 최신 목표 미달로 보고 |
| FastAPI / Pydantic | 0.165.2 / 2.14.4 후보 | 공식 PyPI snapshot; [v2 전환](https://fastapi.tiangolo.com/how-to/migrate-from-pydantic-v1-to-pydantic-v2/); 현재 v1 pin과 동시에 해결 불가 |
| SQLAlchemy / Celery | 2.1.10 / 5.7.0 후보 | 공식 PyPI snapshot; session/savepoint/serialization 및 Redis broker 검사 |
| PostgreSQL | 12 → 19.0 후보 | [지원 정책](https://www.postgresql.org/support/versioning/); 12는 지원 종료. dump/restore 또는 검증된 pg_upgrade 필요, image tag만 변경 금지 |
| Nginx | stable 1.30.8 후보 | [공식 다운로드](https://nginx.org/en/download.html); mainline과 stable 구별, proxy/TLS/upload 검증 |
| Redis server | 8.12.0 GA 후보 | [공식 릴리스](https://github.com/redis/redis/releases), [업그레이드](https://redis.io/docs/latest/operate/oss_and_stack/install/upgrade/); redis-py 8.2.0과 별개, 실제 기존 버전 미확인 |
| Elasticsearch / Logstash / Kibana | 동일 9.5.7 후보 | [릴리스](https://www.elastic.co/docs/release-notes), [준비 절차](https://www.elastic.co/docs/deploy-manage/upgrade/prepare-to-upgrade); 필수 경로 8.14.3 → 최신 8.19.x → 9.5.7; 8.19 exact patch/digest와 Upgrade Assistant 결과는 U0/U8에서 확인 |
| pgAdmin / Compose | 최신 안정 패치 확정 필요 | [pgAdmin 릴리스](https://www.pgadmin.org/docs/pgadmin4/latest/release_notes.html), [Compose 릴리스](https://docs.docker.com/compose/releases/release-notes/); 런타임·이미지 manifest/digest 미확인으로 미확정 |
| supero_data_hub / scripts/package-lock.json | pandas 직접 사용(manifest/lock 없음), json 표준 라이브러리; scripts lock packages={} | U0가 보조 경로를 정적으로 조사해 별도 미해결 항목으로 기록한다. 사용 여부/소유자·현재 환경이 미확인이면 보조 경로만 BLOCKED로 유지하고 앱·서버 G0 baseline과 U1–U8 작업을 막지 않는다. 보조 실행·완료 판정 전에는 해당 사실과 pandas/notebook pins·합성 회귀 검증이 필요하며, U9 전체 완료 전 해소 또는 근거 있는 명시적 제외 승인이 필요하다. 분석 데이터·notebook 실행 또는 npm install은 이 PR에서 금지 |

후보가 설치 불가하면 최신 호환 안정 조합과 막힌 최신 목표를 함께 기록한다. 오래된 버전을 조용히 선택하고 전체 최신화 완료로 보고하지 않는다. 보안 advisory·라이선스·패키지 중단 여부는 후속 검증 대상으로 남긴다.

## Active Entry Points and Bypasses / Relevant Files Reviewed

- 앱: flutter/lib/main.dart의 Firebase.initializeApp, FCM background handler, MultiProvider/runApp. 로그인 login.dart는 google_sign_in 구형 호출을 유지한다. 저장 토큰 읽기 → 인증 요청 → provider 갱신 → 로그아웃 clear → 재진입 차단까지 후속 테스트가 필요하다. 현재 정상 동작이라고 주장하지 않는다.
- 서버: Compose backend 명령은 python app/main.py; main.py는 import 시 create_all을 실행하고 request.state.db middleware와 Depends(get_db)가 함께 존재한다. 두 session 경로의 성공/예외 cleanup을 모두 검증한다. metadata.create_all이 Alembic을 우회하는 경로는 마이그레이션 증거를 대신하지 못한다.
- worker: app.tasks / core/celery_app.py와 /api/v1/task enqueue 경로. eager 단위 테스트만으로 broker 실동작을 통과 처리하지 않는다.
- 스크립트: scripts/test_backend.sh와 scripts/test.sh는 docker-compose legacy 호출이다. 본 PR에서는 실행하지 않았다.
- 검토 범위: 위 표 파일, backend/app/db/session.py, backend/app/tests/test_tasks.py, backend/app/alembic/versions 파일 목록, Compose dev/prod overrides, README와 각 CLAUDE.md. 환경 키·서명 파일·사용자 데이터 내용은 조사 산출물에 복사하지 않는다.

## Main and Alternative Scenarios

정상 시나리오: 격리 baseline 확보 → SDK·서버 후보 버전과 호환 조합 고정 → API/모바일 마이그레이션 → 합성 DB 복구 리허설 → 전체 회귀 검증 → 배포 검토. 각 단계는 이전 단계 증거가 있어야 진행한다.

대체 시나리오: 폐기된 Flutter 플러그인은 유지/교체/제거 선택 근거와 기능 동등성 검증을 요구한다. 신규 OS 하한으로 기기가 제외되면 지원 정책 결정을 보류한다. 최신 Python wheel 또는 native plugin이 없으면 실패를 기록하고 단계 종료를 차단한다. 외부 OAuth/FCM 자격 증명이 없으면 mock 결과와 실기기 미검증을 분리하고 배포를 차단한다.

실패 시나리오: DB restore 무결성 실패, OAuth callback 불일치, background 알림 손실, worker 중복 실행, proxy upload 제한, 세션 leak 중 하나라도 발견되면 관련 단계를 수정하고 해당 검증을 재실행한다. 기대값을 현재 출력에 맞춰 약화하거나 실패 테스트를 삭제하지 않는다.

## Problems / 문제와 검증 연결

- P1: 최신 manifest와 오래된 native build chain/로그인 호출이 혼재한다 → G1/G3/G4.
- P2: Pydantic v1과 최신 서버 후보의 계약 차이가 있다 → G1/G2.
- P3: DB import 부작용·이중 session·기존 fixture 파괴 가능성으로 baseline 자체의 안전성이 입증되지 않았다 → G0/G2/G5.
- P4: PG12 및 ELK 메이저 이동은 tag 치환으로 해결할 수 없다 → G5/G6.
- P5: 무태그 이미지·추적 .venv·테스트 공백 때문에 재현성과 회귀 증거가 부족하다 → G0/G1/G3/G7.

## 보조 데이터 경로 범위 계약

supero_data_hub/parse_history.py:1,3 및 dataparse.ipynb code imports는 pandas와 pandas.json_normalize를 직접 사용한다. json은 표준 라이브러리다. 현재 관리 manifest/lock 및 실제 설치 pandas 버전은 없으므로 설치 버전을 추정하지 않는다. scripts/package-lock.json은 packages={}이고 package.json은 없어서 npm 패키지 후보를 만들지 않는다.

U0 담당자는 코드·notebook import와 호출 경로만 정적으로 조사하고 보조 도구의 사용 여부/소유자/실행 방식·Python 환경을 확인된 사실 또는 UNKNOWN으로 기록한다. 현재 환경을 추정하거나 새 시험 환경을 기존 사용 환경이라고 부르지 않는다. 보조 경로가 앱·서버 시작/검증 경로와 연결되지 않았음을 정적으로 확인한 경우, 보조 사실 미확인은 해당 경로만 BLOCKED로 유지하고 앱·서버의 G0 baseline 및 U1–U8의 독립된 검증·Draft PR 작성을 막지 않는다. 실제 결합이 발견되면 그 결합에 의존하는 작업만 중단하고 독립 검토한다.

보조 도구는 전체 범위에 계속 포함한다. U0는 보조 미해결 항목·근거·해소 조건을 기록해 U9에 명시적으로 인계한다. 사용 중이면 실행 계약/소유자와 실제 Python/pandas/notebook 도구를 확인한 뒤 auxiliary freeze와 합성 CSV 입력→JSON 변환→출력 schema/row count/실패 행 처리 회귀를 수행한다. 그 전에는 보조 경로를 실행하거나 검증 완료로 표시하지 않는다. 실제 사용자 CSV/notebook 실행 금지는 유지한다. U9의 전체 최신화 완료·운영 준비 판정은 보조 사실 및 검증을 해소하거나 비사용 근거와 명시적 사용자 제외 승인을 기록하기 전까지 BLOCKED다. 중간 앱·서버 단계의 통과는 보조 도구 또는 전체 최신화 완료를 의미하지 않는다. 보조 상태와 검증 결과는 앱/서버 79개와 구별해 보고한다.

## G0 격리 선행 계약

후속 baseline 담당자는 **pytest discovery 및 첫 app.main import 이전**에 폐기용 Compose project와 새 DB/Redis volume, 비식별 fixture, 전용 DSN을 준비한다. 환경변수만 바꿨다는 사실은 격리 증거가 아니다. 실제 config가 읽는 DSN과 engine/get_db/request.state.db 경로가 같은 테스트 환경에 연결됨을 확인해야 한다. test DB host는 생성한 project 내부 서비스 allowlist, database 이름은 실행별 고유 prefix `supero_upgrade_test_` allowlist로 제한한다. 값 누락, localhost/외부 host, 운영 DB명, URL parse 실패, 서로 다른 session 대상 중 하나라도 발견되면 import·collection·create/drop을 수행하기 전에 nonzero로 중단한다.

현재 conftest의 `_test` 접미사는 안전 검증으로 인정하지 않는다. middleware와 import-time create_all까지 포함해 모든 연결을 disposable DB로 제한해야 하며, 테스트 context 밖 외부 네트워크는 차단한다. 고의로 잘못된 DSN을 넣었을 때 DB 접속과 생성/삭제가 **0회**인 negative 증거를 먼저 확보한 후 baseline을 실행한다. fixture dependency override가 middleware 연결을 가리지 않는지도 검증한다. 종료 시 DB/Redis cleanup은 해당 실행의 project·volume allowlist만 대상으로 하며, 대상 식별 실패 시 보존하고 중단한다. 구현 방식은 후속 태스크에서 정하되 이 실패 차단·접속 대상 계약은 바꿀 수 없다.

## Proposed Direction / 계약 보존

1. Flutter SDK/Dart, plugins와 native toolchain을 하나의 검증 조합으로 잠근다. Android의 두 wrapper 경로, legacy apply, native Kakao 중복 의존성 및 Google services 구성을 확인한다. iOS Podfile/lock/project 모든 configuration을 일치시키고 OAuth URL scheme·entitlements·키체인 유지 동작을 검증한다.
2. FastAPI/Pydantic v2를 먼저 계약 중심으로 이전한다. endpoint 경로, HTTP status, JSON 키, null/생략, datetime/timezone, 숫자/string 처리, nested workout 순서, validation 422, 권한 에러를 baseline fixture로 비교한다. deprecated Config 및 ORM 변환 변경은 호환성 매핑을 기록한다.
3. SQLAlchemy session·트랜잭션과 Alembic revision chain을 검증한다. import 시 DB 접근과 fixture cleanup이 격리를 우회하지 못하게 한다. 실제 해시를 이용한 password 확인 회귀를 포함해 passlib/bcrypt 조합 변경을 검증한다.
4. Celery/Redis client/server를 분리 관리하고 queue 이름, serializer, retry/backoff, expiry, visibility timeout, ack 및 중복 부작용을 보존한다. notification 중복 발송/손실을 검증한다.
5. PostgreSQL은 합성·비식별 복사본으로 별도 새 volume에 복구한다. 기존 PG12 data volume을 신규 major에 직접 마운트하지 않는다. roles/grants/extensions/encoding/collation/sequences/constraints와 전체 테이블 row count 및 정렬된 내용 checksum을 비교한다.
6. ELK는 공식 필수 경로 8.14.3 → 최신 8.19.x → 9.5.7을 고정하고 세 구성요소 버전, ARM64/AMD64 이미지, TLS/auth, index template/pipeline 및 로그 검색을 검증한다. 업그레이드된 data dir의 binary downgrade를 롤백으로 사용하지 않는다.
7. Nginx/pgAdmin/Compose는 정확한 patch+digest, healthcheck, 준비 대기, 비밀 주입 및 dev/prod override 동작을 함께 점검한다. 기존 credentials를 스펙에 복제하지 않으며 배포 전 교체 필요 여부는 별도 비공개 점검으로 확인한다.

## File-By-File Plan (후속 구현 범위, 이 PR에서 변경하지 않음)

| 파일/영역 | 후속 변경 의도 | 필수 검증 |
|---|---|---|
| flutter/pubspec.yaml, pubspec.lock | 전체 직접/전이 패키지와 SDK 정합성 | clean resolve, outdated, lock 재현성 |
| flutter/android/{settings,build}.gradle, app/build.gradle, 두 wrapper | plugins DSL, 호환 AGP/JDK/Kotlin, SDK targets | debug/release APK 및 AAB, native plugin smoke |
| flutter/ios/Podfile, Podfile.lock, Runner.xcodeproj | 지원 deployment target/native packages 정합 | simulator build, device/archive 및 기존 앱 update |
| flutter/lib/main.dart, pages/login, repository, providers, src/utils | SDK 변경에 필요한 최소 API migration | auth·저장 토큰·push·navigation·network failure |
| backend/Dockerfile, requirements.txt, pyproject.toml | Python·의존성 재현 가능한 pin | clean image, pip check, advisory scan |
| backend/app/db/{schemas,session,crud*}, core/security.py, main.py | v2 ORM/serialization/session/auth 대응 | OpenAPI+JSON 계약, 실제 hash auth, 예외 cleanup |
| backend/conftest.py, app/tests, routers/tests | 격리와 characterization 회귀 | disposable DB/worker에서 전체 pytest |
| backend/app/alembic, docker-compose*.yml | DB/서비스 버전 및 격리·복구 절차 | upgrade head/heads, restore compare, compose validation |
| nginx/, logstash/, scripts/ | proxy/ELK/Compose v2 명령 정합 | upload/TLS/log flow, 세 override 조합 |
| 후속 CI 정의 및 Flutter 테스트 | 현재 없는 검증을 실행 가능한 gate로 제공 | 실패 시 병합 차단, 비밀 없는 로그 |

## 검증 계약 / Testability

모든 후속 실행 증거는 commit SHA, exact SDK/이미지 digest, 명령·종료 코드, 환경·아키텍처, 비식별 로그, 재현 절차를 포함한다. 미실행은 NOT RUN/BLOCKED로 기록하고 pass로 계산하지 않는다. 계획 검증 점수와 실제 제품 검증은 별개다.

| Gate | 실행 및 판정 |
|---|---|
| G0 baseline | 폐기 가능한 DB·Redis·volume와 sandbox credentials만 허용. 기존 backend 테스트를 실행하고 알려진 실패별 이유/재현 추가. 모든 pre-existing failure의 분류 없이 다음 단계 금지 |
| G1 resolution | 선택 Flutter/Python의 clean dependency resolution, flutter pub outdated, pip check, 이미지 manifest/digest 확인. 전이 의존성 충돌 0; 최신 미달은 명시 예외 결정 없으면 차단 |
| G2 API | pytest backend 전체, OpenAPI/응답 fixture diff, 권한 없는 요청·expired JWT·invalid input·multipart·pagination·nested workout 비교. 미승인 계약 변경 0, 실패 테스트 0 |
| G3 mobile | 전체 G3는 flutter analyze, flutter test(새 feature 회귀 포함), Android release APK/AAB, iOS simulator 및 device archive. U2의 부분 G3-Android는 U2가 작성할 최소 의미 있는 Dart/widget 회귀 테스트와 Android compile만, U3의 부분 G3-iOS는 iOS compile만 담당하며 전체 G3를 대체하지 않는다. U2 최소 테스트는 SDK/plugin 경계의 adapter 성공·취소·오류와 token/provider clear 동작을 외부 네트워크 없이 검증하며 빈 suite나 앱 골격 smoke만으로 통과 불가. U4가 전체 기능 테스트, U9가 통합 전체 G3를 책임진다. 신규 진단/빌드 실패 0; 기존 진단은 baseline과 원인별 처리. 빈 테스트 suite를 통과로 계산 금지 |
| G4 사용자 흐름 | 실제 시험 계정으로 email/Google/Kakao/Apple 로그인, 실패/취소·재로그인·logout token clear, 운동 저장/재실행 복원, 통계/피드/좋아요·댓글, 업로드/선택·권한 거절, FCM foreground/background/terminated 수신 및 tap, local alarm, review/share/ads smoke. Android+iOS 결과 기록 |
| G5 data | 합성 DB Alembic upgrade head와 PG major restore, row count/content checksum/sequence/권한 비교, 취소/복구 rehearsal. 데이터 손실·중복 0, migration head 충돌 0. U6는 격리 결과와 게시된 PR의 독립 검토를 개발 통합 기준으로 삼는다. U9 전체 완료·배포 준비에는 대표 규모·필수 확장과 권한에서 승인된 RPO/RTO·최대 쓰기 중단 시간 충족 증거가 추가로 필요하다 |
| G6 async/infra | real Redis broker enqueue→worker→결과/외부 부작용 mock, retry/kill/restart/중복 delivery; Nginx→API, ELK log ingestion/search; base+dev/base+prod Compose config와 health. broker 중단 후 유실/중복 부작용 0 |
| G7 운영 준비 | 비교 가능한 staging 부하에서 API p95가 baseline 대비 10% 초과 악화하거나 오류율이 0.1%p 초과 증가하면 차단(계획 기준). 관련 critical/high exploitable advisory 미해결 0. 서명·비밀·DB 접근과 롤백 증거 완비 전 배포 불가 |

명령은 후속 계획이며 이번 PR에서 실행하지 않았다. API 모듈 import도 create_all 부작용이 있으므로 격리 DB 준비 전 pytest/collect-only를 실행하지 않는다. 기존 test_main 기대값 불일치, nonexistent frontend test, Flutter 테스트 부재를 baseline defect로 분류하고 원인 해결 없이 삭제·skip으로 감추지 않는다.

## Rollback / Failure Handling

각 구현 단계는 독립 commit과 이전 exact pins/lock/image digests로 되돌릴 수 있어야 한다. DB/ELK는 snapshot 및 restore를 검증한 새 volume/cluster로 전환하며 이전 저장소를 보존한다. PG 전환 전 쓰기를 중단하고 최종 백업을 검증한다. 전환 후 쓰기가 발생했으면 이전 DB로 단순 복귀 시 데이터 손실이 생기므로 쓰기를 멈추고 변경분 reconciliation 계획이 확인될 때까지 복귀를 보류한다. Redis persistence/미처리 task를 보존하고 drain 후 전환한다. 모바일은 downgrade 설치가 불가능할 수 있어 이전 버전과 호환 서버 유지 및 수정 release가 복구 수단이다. 현재 PR은 문서만이므로 branch revert로 복구할 수 있다.

## Risks and Open Questions

- 실제 배포 여부, 서버 버전/digests/CPU, DB 규모·extensions, Redis persistence/queue 상태, 검색 인덱스와 downtime/RPO/RTO는 확인하지 않았다. 운영 연결·배포 전에 소유자와 확인해야 한다.
- Flutter exact stable patch/hash, pgAdmin/Compose exact stable 및 모든 이미지 digest 미확정. 스펙의 후보 버전은 구현 착수 시 공식 메타데이터로 재조회해 freeze한다. 해당 단계의 필수 freeze 표에 빈칸이 있으면 그 단계 완료를 승인하지 않는다. 보조 경로 UNKNOWN은 위 별도 인계 계약에 따라 U9 전체 완료를 차단하며, 무관한 앱·서버 단계의 시작 조건으로 확대하지 않는다.
- Python 3.15/native plugin 및 SDK 지원, iOS 최소 버전·지원 기기 정책, 폐기 패키지 대체, Syncfusion/Redis/Elastic 라이선스 적합성은 검증 대기다.
- 추적된 .venv는 재현 환경으로 사용하지 않는다. 제거는 별도 명시된 구현 범위에서 다루며 이 PR에서는 보존한다. 데이터 hub CSV/notebook의 개인 데이터는 실행·업로드·fixture 재사용하지 않는다.
- 이 조사에서는 SDK 설치, package install/upgrade, 앱 빌드, pytest, 컨테이너 실행, DB 접근을 하지 않았다. 문서 검증 통과는 위 G0–G7 통과나 업데이트 완료를 의미하지 않는다.

## Reader Aids / 산출물

[의존성 표](dependency-inventory.md) → [전체 단계 계획](supero-stack-upgrade_phase_plan.md) → [최종 검토](result.md). 단계 계획은 다음 PlaySpec phase에서 작성한다. 검토자는 증거 표로 현재 상태, 후보 표로 목표, G0–G7로 실행 완료 조건을 구분해서 읽는다.

## U0 bootstrap 수리 보완 — 2026-12-06

사용자의 현재 전체 업그레이드 진행 지시에 따라, 격리 baseline 기동을 막는 기존 오류를 U0에서 최소 수리한다. `backend/app/db/models.py`의 User.body_stats, Workout.routinedatas, History.exercises, Exercises.exercises, Famous.routinedata, Notification.content 6개 plain JSON 컬럼에서 불가능한 기본 B-tree `index=True`만 제거한다. JSON 타입·nullable·default·키·기타 인덱스·API는 유지한다. 운영 인덱스 DROP, DB 접속, Alembic 실행 또는 JSONB 변환은 포함하지 않는다. 기존 실패 원본을 보존하고, 수정 후 새 disposable project에서 DDL/import·양성 G0·기존 전체 pytest를 실행하여 수리된 baseline으로 분리 보고한다. 기존 migration의 JSONB와 모델 JSON 차이는 U1/U6 검증 의무로 남긴다. rollback은 이 6개 선언 변경의 revert이며 운영 schema 호환성을 주장하지 않는다.

Flutter 후보 충돌은 사용자 선택 대기 대신 scratch에서 최신 upstream 및 동등 기능 대체안을 조사한다. HTML 입출력·편집·업로드·플랫폼·라이선스·native 지원을 비교하고, 적용 계획을 독립 검토하여 실제 교체는 U2/U4에서 수행한다. 임의 downgrade·dependency override·기능 삭제로 해결하지 않는다. 기존 필수 freeze 및 G0 종료 기준을 완화하지 않으며, 새 정확한 artifact hash의 독립 승인 전 구현을 진행하지 않는다.
