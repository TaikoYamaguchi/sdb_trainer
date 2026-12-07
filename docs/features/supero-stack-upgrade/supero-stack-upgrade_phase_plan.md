# Supero 업그레이드 단계 계획

기준: [승인된 전체 명세](supero-stack-upgrade_total_spec.md), PlaySpec task `supero` 및 독립 검증 후속 task `supero-independent-validation`, workflow `total-plan`, commit `25163b2a`. 이 문서는 후속 구현을 위한 계획이며 **이번 PR에서는 어느 단계도 실행하지 않는다**. child task/자동 큐/배포를 생성하지 않는다. 전체 명세의 P1–P5와 G0–G7 용어를 그대로 사용한다.

## 단계 요약과 의존성

| 단계 | 범위 | 선행 조건 | 종료 gate | 문제 |
|---|---|---|---|---|
| U0 | 격리 앱·서버 baseline/freeze, 보조 경로 정적 조사·미해결 인계 | 운영 대상·접근 경계 확인 | G0, G1의 후보 목록 | P3/P5 |
| U1 | Python·FastAPI·Pydantic·ORM | U0 | G1/G2 | P2/P3 |
| U2 | Flutter/Dart·Android toolchain | U0, API fixture 고정 | G1/부분 G3-Android | P1/P5 |
| U3 | iOS toolchain/native 정합 | U2 SDK freeze | 부분 G3-iOS | P1 |
| U4 | 모바일 plugin API 및 사용자 흐름 | U1/U2/U3 | G2/G3/G4 | P1/P2 |
| U5 | Celery·Redis client/server | U1 | G1/G6 async | P2/P4 |
| U6 | PostgreSQL major 복구 리허설 | U1, 비식별 DB·접근 정책 | G2 및 G5의 격리 복구 검증. 운영 목표 충족은 U9에서 판정 | P3/P4 |
| U7 | Nginx·Compose·pgAdmin | U1/U5/U6 | G1/G6 proxy | P4/P5 |
| U8 | ELK 지원 경로 | U0, index/snapshot 정책 | G1/G6 logs | P4 |
| U9 | 통합 회귀 및 운영 검토 자료 | U4/U5/U6/U7/U8 | G0–G7 전체 | P1–P5 |

U2는 U1의 API fixture를 읽되 서버 API 계약 변경에 의존하지 않는다. U6/U8은 운영 데이터에 접근하지 않는 격리 리허설이다. 모든 DB/volume 변경은 후속 태스크의 명시된 대상에만 적용한다. 사용자 요청 범위 밖 운영 변경에는 이 문서가 권한을 부여하지 않는다.

## 공통 handoff / 검증 증거 계약

후속 담당자는 시작 전에 현재 repo/worktree/활성 소유자, 승인 명세·계획 revision, 선행 gate, exact 버전/lock/image digest, 되돌릴 commit 및 데이터 백업 경로를 확인한다. 아래는 후보를 검증하는 작업 순서이며 실행 권한을 대신하지 않는다. 각 단계는 하나의 scoped 구현 태스크로 분리하고 검토 가능한 변경으로 제출한다. 이번 문서 작성 작업에서는 그 태스크를 만들거나 실행하지 않는다.

모든 명령은 격리 실행 환경에서 수행한다. 실행 로그는 commit SHA, exact 버전, 플랫폼·CPU, 명령·exit code, 결과·비식별 증거, 실패 원인, 재현 절차를 남긴다. PASS/FAIL/BLOCKED/NOT RUN 표기는 보고서 상태이며 앱/DB 스키마 enum 변경이 아니다. block 상태를 pass로 치환하지 않는다. 전체 명세 G7의 p95 10%/오류율 0.1%p 기준을 재사용한다.

아래 앱 내부 상태·clear 동작은 보존 목표다. 현재 완전 구현되거나 정상 작동한다는 주장이 아니다. 각 단계 완료는 관련 gate 통과를 뜻하며 전체 최신화 완료와 구분한다. 후보 freeze에는 앱/서버 79개 직접 의존성·전이 해석 결과, SDK patch/hash, Python patch, AGP/Gradle/JDK/Kotlin, iOS/Xcode/Pods, 서비스 image tag/digest/CPU 및 라이선스·보안 판단을 기록한다. 앱/서버의 필수 freeze 빈 값 또는 안정/지원 여부 미확인은 U0 종료를 차단한다. 별도 보조 pandas 1개와 notebook 도구는 U0에서 정적 조사해 확인된 값 또는 UNKNOWN, 미해결 근거와 해소 조건을 기록한다. 앱·서버와 결합이 없음을 확인하면 보조 환경 UNKNOWN은 U0 및 U1–U8을 막지 않으며, 보조 실행/완료 및 U9 전체 완료 전에는 사실·pins·합성 회귀를 해소해야 한다. 최신 불가 항목은 별도 blocker로 남기고 전체 최신화 성공으로 보고하지 않는다.

## U0 — 안전 baseline / 버전 확정

- 범위/파일: backend/conftest.py, config/DB session 초기화 경로, 기존 테스트, manifests/locks, Compose overlays 및 신규 비식별 fixture/증거. root의 추적 .venv와 실제 컨테이너 환경을 구분한다.
- 진입/상태/전파: pytest collection 이전 test project 전용 DSN·네트워크·volume를 설정하고, G0의 host/name allowlist와 모든 engine/get_db/request.state.db 대상 일치를 검증한다. import-time create_all과 autouse create/drop도 동일 대상으로만 전파돼야 한다.
- clear/실패: 잘못된 DSN이면 첫 import/접속 전에 중단, 접속·create/drop 0회 증거 확보. 종료 cleanup도 실행 project allowlist 안에서만 수행. 미확인 대상은 보존하고 차단한다.
- 사용자 결과: 기존 동작과 알려진 실패가 재현 가능한 baseline으로 남아 업그레이드 회귀와 구별된다.
- 검증: 전체 명세 G0 negative test 선행 → disposable DB에서 backend pytest; test_main 기대값과 실제 응답 불일치, frontend 없는 legacy test script를 각각 분류. Flutter 테스트 없음은 NOT RUN 기록. SDK/이미지 레지스트리 확인과 native plugin 지원표로 freeze한다.
- 보조 경로 책임/종료: U0가 supero_data_hub/parse_history.py와 dataparse.ipynb imports·호출 경로 및 앱·서버와의 결합을 정적으로 조사하고 사용 여부/소유자/실행 방식·환경을 확인 사실 또는 UNKNOWN으로 기록한다. 결합이 없으면 미확인은 보조 경로만 BLOCKED로 남기고 앱·서버 G0 baseline/freeze/후속 독립 작업은 계속한다. 미해결 항목·근거·해소 조건을 U9에 인계해야 U0의 조사 의무를 충족한다. 결합이 발견되면 그 결합에 의존하는 작업만 독립 검토 전 보류한다.
- 보조 실행/전체 완료 조건: 실제 현재 사용 환경을 추정하지 않고, 해당 실행 계약·소유자·Python/pandas/notebook 도구를 확인한 뒤 auxiliary exact pin/전이 의존성/라이선스 및 합성 CSV 입력→JSON 변환→출력 schema/row count/잘못된 행 처리 회귀를 검증한다. 그 전에는 보조 실행이나 검증 완료를 주장하지 않는다. 실제 CSV/notebook 실행 금지와 비사용 근거+명시적 제외 승인 조건은 유지한다. scripts/package-lock.json은 packages={}이므로 npm 패키지를 추정하지 않는다. 보조 결과는 앱/서버 79개와 별도로 보고하고 미해결 상태는 U9 전체 완료를 차단한다.
- 제외: 운영 접속·데이터 가져오기·전체 업그레이드·테스트 삭제. 기존 .venv 제거는 별도 보존/cleanup 범위 결정 없이 하지 않는다.
- 롤백: baseline 변경 commit revert, 생성한 test project 자원만 확인 후 정리.

## U1 — 서버 런타임·스키마·ORM

- 범위/파일: backend/Dockerfile, requirements.txt, pyproject.toml, app/main.py, db/schemas.py·session.py·crud*, core/security.py 및 연관 테스트. 정확한 후보는 inventory와 U0 freeze를 사용한다.
- 진입/상태/전파: Nginx→FastAPI router→Pydantic 입력→SQLAlchemy 저장→response model 순서를 보존한다. v1 orm_mode를 v2 from_attributes에 대응시키고, fixture로 type coercion/null/omission/datetime/nested 리스트 및 422 응답을 비교한다. middleware와 Depends 세션은 모든 예외 경로에서도 닫혀야 한다.
- clear/실패: 요청 실패시 transaction rollback과 session cleanup; invalid/expired JWT 및 잘못된 hash는 인증 거절. 실제 기존 형식 hash 검증 회귀 포함, password verification mock만으로 통과 불가.
- 사용자 결과: 기존 설치 앱의 로그인, 운동 CRUD와 JSON 해석이 동일하게 유지된다.
- 검증: clean Python image에서 install/`python -m pip check`, 격리 DSN 검증 후 `python -m pytest`(backend cwd), OpenAPI 및 대표 JSON fixture diff. 승인 없는 API 변화 0, 모든 프로젝트 테스트 통과. Python 3.15/native wheel 또는 SQLAlchemy 2.1 호환 불가면 명시 blocker.
- 제외: 불필요한 API 재설계·DB major 전환·데이터 정리.
- 롤백: 기존 server pins/image digest로 복귀. 새 schema 변경이 필요하면 별도 Alembic·양방향 앱 호환 계획 없이는 진행 금지.

## U2 — Flutter / Android 빌드 체인

- 범위/파일: Flutter SDK pin 기록, pubspec.yaml/lock, 컴파일에 필요한 lib/ plugin API 호출의 최소 대응, android/settings.gradle·build.gradle·app/build.gradle, 두 Gradle wrapper와 Google services 설정. baseline은 lock의 Flutter >=3.38.1/Dart >=3.10.0 하한을 충족해야 한다.
- 진입/상태/전파: 선택 Flutter stable template/공식 compatibility matrix를 기준으로 AGP/Gradle/JDK/Kotlin/compileSdk/targetSdk를 묶는다. legacy apply와 jcenter 경로를 migration하고 직접 Kakao native 의존성 중복을 확인한다. 플러그인 등록→Activity→Dart callback 연결이 유지돼야 한다.
- clear/실패: plugin 초기화 오류를 조용히 무시하지 않고 빌드를 차단한다. app reinstall만 테스트하지 말고 기존 앱 update에서 secure storage·알림 채널 유지/clear를 확인한다.
- 사용자 결과: Android 앱의 실행과 기존 데이터 접근이 보존된다.
- 최소 테스트 소유권: U2가 최신 SDK/plugin 경계에 대한 의미 있는 Dart/widget 회귀를 작성한다. 최소 SDK/plugin adapter 성공·취소·오류와 token/provider clear 결과를 fake/mock으로 검증하며 외부 네트워크를 호출하지 않는다. 빈 suite, 단순 앱 골격 smoke 또는 U4의 후행 테스트를 기다리는 방식으로 U2를 완료할 수 없다. 실제 OAuth/FCM·사용자 전체 흐름은 U4 책임이다.
- 검증: `flutter --version`, `flutter pub get`, `flutter pub outdated`, `flutter analyze`, `flutter test` 및 `flutter build apk --release`, `flutter build appbundle --release`. 최신 plugin API 컴파일 대응은 U2가 직접 소유하며 후행 U4에 넘기지 않는다. U2 종료에는 최소 호출 대응을 포함한 실제 Android release 컴파일 통과가 필수다. 부분 G3-Android 종료는 위 최소 회귀 tests + analyze + Android release APK/AAB compile 통과이며 전체 G3 통과가 아니다. 실제 iOS·OAuth/FCM·사용자 기능은 각각 U3/U4에서 검증하고 U9에서 전체 G3를 통합 확인한다.
- 제외: 앱 ID 변경·UI 리뉴얼·release signing 배포. debug signing으로 성공한 빌드는 배포 승인 증거가 아니다.
- 롤백: SDK/lock/native toolchain commit을 하나의 호환 단위로 복구.

## U3 — iOS native 정합

- 범위/파일: ios/Podfile/lock, Runner.xcodeproj 및 필요 native plugin 설정. U2와 동일 Flutter/Dart freeze를 사용한다.
- 진입/상태/전파: Podfile 13.0과 project 일부 12.0을 선택 SDK·plugin 최소 요구조건에 맞춘다. app start→Firebase/OAuth plugin 등록→URL callback→Dart state 전달을 유지한다.
- clear/실패: login cancel/error 및 로그아웃 keychain clear 후 재시작을 검증한다. entitlement/signing 접근이 없으면 device 항목은 BLOCKED다.
- 사용자 결과: 기존 iOS 설치에서 로그인 상태·운동 기록이 보존되고 알림이 수신된다.
- 검증: Pods clean resolution 재현, `flutter build ios --simulator`, `flutter build ios --release --no-codesign`은 컴파일 증거만 사용. U3 부분 G3-iOS 종료는 simulator·no-codesign release compile 및 native 설정 정합 검사다. 실제 서명 archive/시험 기기 update/launch/OAuth/FCM은 U4의 전체 G3/G4 필수 증거이고 U9가 통합 확인한다. 지원 기기 축소는 영향 결정 전 차단한다.
- 제외: bundle ID/entitlement 무단 변경·App Store 제출.
- 롤백: 이전 SDK/Pods/project 조합 복구. 기기 앱 downgrade를 복구 수단으로 가정하지 않는다.

## U4 — 플러그인 API / 사용자 동작

- 범위/파일: lib/main.dart, pages/login, repository/providers, src/utils 알림·인증·미디어 경로; 기능 회귀 테스트. U2가 이미 최소 API 컴파일 대응과 Android build를 완료한 뒤 시작한다. U4는 컴파일 대응을 선행 단계에 공급하지 않으며 실제 상태 전파·취소·clear 및 외부 공급자 동작 회귀를 소유한다. 전체 기능 G3/G4는 이 단계 책임이고 U9가 통합 검증을 최종 확인한다.
- 진입/상태/전파: google_sign_in 7 선언과 구형 생성자/signIn/currentUser 호출을 최신 API로 대응; Google/Kakao/Apple/Firebase/email 결과→서버 JWT→secure storage→provider→navigation 순서를 fixture/실기기로 검증한다. FCM foreground/background/terminated callback과 notification tap→화면 갱신, upload progress/error/cancel도 추적한다.
- clear/실패: logout/토큰 만료시 저장 토큰과 provider 상태 제거, 재진입 차단; 권한 거절·네트워크 실패·중복 tap에 중복 요청/저장이 없어야 한다. push 취소/구독 해제도 확인한다.
- 사용자 결과: 운동 저장 후 앱 재시작 복원, 통계/피드/좋아요/댓글, 이미지 업로드, 알림·timer, share/review/ads 및 이메일 동작을 보존한다.
- 검증: widget/unit/integration 회귀, Android+iOS 전체 G4 매트릭스. mock과 provider sandbox 실검증을 분리하며 자격 증명 부재는 BLOCKED. `flutter analyze`, `flutter test`, 양 플랫폼 release 재빌드 실패 0.
- 제외: 새로운 로그인 공급자·신기능·UI 재설계. 폐기 plugin 교체는 같은 사용자 계약과 라이선스 검토를 전제로 별도 변경 근거를 남긴다.
- 롤백: 기존 API 호환 서버 유지와 앱 수정 release; package downgrade만으로 기기 데이터를 복구한다고 가정하지 않는다.

## U5 — Celery / Redis

- 범위/파일: requirements.txt, app/tasks.py, core/celery_app.py, Compose redis/worker 설정과 테스트. Redis server 버전과 redis-py client 버전은 별개 freeze 항목이다.
- 진입/상태/전파: /api/v1/task 및 실제 notification task enqueue→broker queue→worker ack→결과/부작용까지 추적한다. queue 이름과 serializer를 유지한다.
- clear/실패: retry/backoff, worker crash/restart, Redis 일시 단절, redelivery에서 task 유실·중복 알림 부작용을 검사한다. 미처리 queue drain/보존 후 전환하고 임의 FLUSHALL 금지.
- 사용자 결과: 비동기 알림이 누락되거나 중복 발송되지 않는다.
- 검증: real isolated Redis+worker integration, duplicate delivery/timeout/expiry/visibility/ack negative 시나리오. eager test만으로 G6 승인 불가. Python 3.15 지원 불충분 시 최신 목표 blocker로 남긴다.
- 제외: 운영 queue drain/기동·무단 serializer 변경.
- 롤백: broker persistence backup과 기존 worker/client/digest 복원; 신규 payload가 구 worker에서 처리 가능한지 사전 검증.

## U6 — PostgreSQL 12 → 최신 major

- 범위/파일: Compose postgres/client 이미지, Alembic·DB 호환성 테스트 및 복구 runbook. 현재 DB 규모·extensions·RPO/RTO·쓰기 중단 시간은 운영 계획 전 확인한다.
- 진입/상태/전파: PG12 합성 source DB에서 역할/권한·schema·data·sequence·extension을 추출해 새 major의 **별도 volume**에 복구하고 API CRUD까지 읽기/쓰기 결과를 확인한다. 공식 지원 dump/restore 경로를 우선 리허설하며 pg_upgrade 선택 시 별도 지원 경로 검증이 필요하다.
- clear/실패: 실패 restore는 테스트 volume만 격리; source 보존. 전환 후 쓰기가 생기면 구 DB 복귀 전 변경분 reconciliation이 필요하다.
- 사용자 결과: 모든 기존 운동 기록과 계정 관계가 보존된다.
- 검증: `alembic heads`, 격리 DB에서 `alembic upgrade head`; 전체 table row count/정렬 checksum, PK/FK/unique/sequence, timezone/encoding/collation/roles/extensions 비교. CREATE_ALL만으로 migration 통과 금지. U6 개발 통합에는 격리 복구·원본 중단 상태의 PG12 복귀·전환 후 쓰기 보존·G2 검증과 게시된 최종 커밋의 독립 승인이 필요하다. PR의 실제 병합으로 U7 의존성을 해제한다. 운영 G5는 U9가 인수한다.
- 제외: 운영 migration·PG12 volume을 새 major에 직접 연결·실사용 데이터 dump를 PR에 포함.
- 롤백: pre-cutover snapshot restore + 구 server digest. 신규 쓰기 차이 미해결이면 복귀/배포 보류.

## U7 — Nginx / Compose / pgAdmin

- 범위/파일: nginx/, Compose base/dev/prod, scripts/build/test 관련 경로. exact stable patch/digest와 호스트 CPU를 U0 freeze에서 가져온다.
- 진입/상태/전파: Compose v2로 base+dev/base+prod를 해석하고 backend/worker/DB/broker readiness를 확인한다. Nginx→API upload/timeout/forwarded header/TLS, pgAdmin→시험 DB 접근이 유지돼야 한다.
- clear/실패: dependency restart시 요청 오류/연결 누수 없이 회복하는지 확인; TLS·인증·volume 대상 오류는 startup 실패로 표출하고 로그에 비밀을 남기지 않는다.
- 사용자 결과: API 접근과 큰 파일 업로드가 보존되고 서비스 재기동 후 회복한다.
- 검증: 비밀 주입 없는 fixture 환경에서 `docker compose -f docker-compose.yml -f docker-compose.dev.yml config --quiet`, prod 조합 동일; 이후 격리 stack health/HTTP/upload/DB 연결 테스트. pgAdmin 관리 기능 접근 제한 확인. 실제 서비스 credentials는 별도 비공개 관리.
- 제외: 운영 포트 변경·네트워크 노출 확대·임의 credential 교체·배포.
- 롤백: 이전 이미지/config 조합과 보존 volumes 사용, schema major 차이는 U6 절차 적용.

## U8 — Elasticsearch / Logstash / Kibana

- 범위/파일: Compose ELK 이미지와 logstash pipeline, 관련 로그 검증 fixture.
- 진입/상태/전파: 공식 필수 경로 **8.14.3 → 최신 8.19.x → 9.5.7**로 이동한다. U0가 8.19 exact patch/digest를 freeze하며 임의의 다른 중간 8.x로 대체하지 않는다. 각 지원 경로·세 구성요소 호환 매트릭스와 Upgrade Assistant/reindex/snapshot을 검증한다. Nginx log→Logstash→index→Kibana search가 동일 필드/시간을 유지해야 한다.
- clear/실패: 인증/TLS 실패, pipeline reject, 재기동 중 replay/중복 처리와 index 오류를 확인한다. 폐기 index·retention 변경은 별도 정책 결정 없이 하지 않는다.
- 사용자 결과: 오류 조사에 필요한 로그를 계속 조회할 수 있다.
- 검증: 세 이미지의 같은 version, ARM64/AMD64 manifest/digest, snapshot restore, 모든 critical deprecation 해결, fixture log 유입 count/query 비교. 지원 중간 경로 미확정 또는 snapshot 복구 실패면 G6 차단.
- 제외: 운영 cluster 접근·모니터링 플랫폼 교체·기존 data dir binary downgrade.
- 롤백: 이전 version의 별도 cluster에 pre-upgrade snapshot restore. 신규 쓰기 로그는 보존/replay 검증 후 전환.

## U9 — 통합 회귀 / 운영 검토 자료

- 범위: 구현 변경들을 합친 검증 branch, CI gate, 결과/rollback/handoff 문서. 신규 기능 개발 제외.
- 진입/상태/전파: 기존 앱과 신규 앱 각각→후보 Nginx/API→PG/Redis/worker→push와 UI 최종 상태까지 통합 검증한다. 모든 clear/logout/retry 경로를 다시 확인한다.
- 검증: G0–G7 전체 실행, clean runner 재현, 두 플랫폼 실기기, 시험 OAuth/FCM, 백업 복구·worker crash·DB fail 복구. 같은 staging 부하에서 p95 10%/오류율 0.1%p 회귀 기준과 advisory 기준 적용. 빈/skip suite나 mock-only OAuth/FCM으로 완료 선언 금지.
- U6에서 인수한 운영 G5는 U9 이슈 #14가 추적한다. 운영 DB 규모와 필수 확장·권한을 확인하고, 승인된 허용 데이터 손실량(RPO), 서비스 복구 시간(RTO), 최대 쓰기 중단 시간에 맞춰 대표 부하에서 복구와 쓰기 정합성을 독립 검증한다. 증거가 부족하면 U9 전체 완료와 배포 준비는 BLOCKED다.
- 보조 인계 종료: U0가 넘긴 보조 UNKNOWN/BLOCKED 항목은 U9 전체 완료 전 실제 사용 계약·환경·auxiliary pins·합성 회귀 증거로 해소하거나 비사용 근거와 명시적 사용자 제외 승인을 기록한다. 미해결이면 전체 최신화/운영 준비 판정은 BLOCKED다. 중간 앱·서버 PR 통과로 이를 해소한 것처럼 표시하지 않는다.
- 산출물: 모든 후보의 exact freeze와 적용 결과, 실패/예외 승인 근거, 데이터 무결성·복구 증거, 운영 RPO/RTO, 배포 전 확인 목록. 운영 정보 미확인·credential 미비·unsigned archive만 있으면 배포 준비 BLOCKED.
- 롤백: 전체 명세의 단계별 복구를 리허설하고 신규 쓰기 이후 데이터 reconciliation 증거를 포함한다.
- 제외: 운영 배포·스토어 제출·PR merge. 실제 전환은 명확한 대상과 별도 현재 승인이 있을 때만 진행한다.

## 위험과 종료 조건

최신 안정 버전은 구현 시점에 변할 수 있다. [레지스트리 snapshot](registry-snapshot.json)은 조사 근거이며 install lock이 아니다. 전체 최신 후보 중 하나라도 지원/호환성 실패면 정확한 실패 항목과 대체 조합을 제시하고 전체 최신화 완료를 보류한다. G0 안전 계약과 API/data 계약을 약화해 진행하지 않는다.

현재 완료 가능한 것은 계획 문서 검토와 PR 제출뿐이다. 구현 결과·성능·빌드 성공·DB 복구 성공은 이번 계획 PR의 완료 조건이 아니며 실행한 것처럼 표시하지 않는다.

## U0 bootstrap 수리 보완 — 2026-12-06

사용자의 현재 전체 업그레이드 진행 지시에 따라, 격리 baseline 기동을 막는 기존 오류를 U0에서 최소 수리한다. `backend/app/db/models.py`의 User.body_stats, Workout.routinedatas, History.exercises, Exercises.exercises, Famous.routinedata, Notification.content 6개 plain JSON 컬럼에서 불가능한 기본 B-tree `index=True`만 제거한다. JSON 타입·nullable·default·키·기타 인덱스·API는 유지한다. 운영 인덱스 DROP, DB 접속, Alembic 실행 또는 JSONB 변환은 포함하지 않는다. 기존 실패 원본을 보존하고, 수정 후 새 disposable project에서 DDL/import·양성 G0·기존 전체 pytest를 실행하여 수리된 baseline으로 분리 보고한다. 기존 migration의 JSONB와 모델 JSON 차이는 U1/U6 검증 의무로 남긴다. rollback은 이 6개 선언 변경의 revert이며 운영 schema 호환성을 주장하지 않는다.

Flutter 후보 충돌은 사용자 선택 대기 대신 scratch에서 최신 upstream 및 동등 기능 대체안을 조사한다. HTML 입출력·편집·업로드·플랫폼·라이선스·native 지원을 비교하고, 적용 계획을 독립 검토하여 실제 교체는 U2/U4에서 수행한다. 임의 downgrade·dependency override·기능 삭제로 해결하지 않는다. 기존 필수 freeze 및 G0 종료 기준을 완화하지 않으며, 새 정확한 artifact hash의 독립 승인 전 구현을 진행하지 않는다.
