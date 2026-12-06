# U0 명시적 compatible recipe 추가 독립 검증

검토자 `/root/playspec_independent_review`, 작성자 `/root`. 고정 대상 commit `886cdaf70baca444e370a6ff8a885b5b8602779d`. 검토 대상 파일은 수정하지 않았다. 이전 `16660632` 조건부 qualification 검토에 대한 추가 검증이며 focused_tests/final/PR 단계 검토나 phase completion은 아니다.

## 심각도순 findings 및 판정

**미해결 actionable finding 또는 이번 implementation 증거 범위의 blocker 없음. APPROVED: 현재 조건부 U0 spec에 따른 implementation 증거 정리를 마치고 다음 공식 검증 단계로 넘기기에 충분하다.** 작성자의 점수나 자기 승인을 승인 근거로 사용하지 않고 새 recipe, image, 실제 실행 결과와 이전 검증 graph를 직접 대조했다.

향후 focused_tests/final/PR 독립 검토는 여전히 필요하다. 이는 구현 증거 부족이라는 현재 blocker와 구분된다. 최신 HTTPX0.29.0 strict graph FAIL, 전체 기존 backend baseline FAIL, Python3.15 vendor support/API/provider/native/device 미검증, Syncfusion 권리 미확인과 영향받는 추가 use/U2/U9 제한, 전체 latest/U9 완료 제한을 해제하지 않는다. 현재 문서의 추가 독립 검증 pending 문구는 이 보고서 이전의 상태로 사실에 부합하며, 이 보고서가 완료한 검증을 후속 기록에 전사하면 된다. 그 문구 자체를 추가 구현 blocker로 판정하지 않는다.

## Recipe 및 image 직접 확인

1. raw byte 비교로 python-compatible.Dockerfile이 strict python.Dockerfile의 유일한 `httpx==0.29.0`을 `httpx==0.28.1`로 바꾼 것임을 확인했다. 나머지 bytes, digest-pinned Python3.15.2 base, 공식 PyPI index와 다른25개 exact latest pins가 같다. 명시적26개 direct pins가 requirements.txt와 정확히 일치한다. dependency override/metadata 변경/미출시 SDK/app source COPY가 없다.
2. author clean stdin build log의 실제 성공 설치/pipcheck/export image identity를 확인했다. 독립 build 재실행은 하지 않았다. 실제 image inspect/history로 linux/arm64, Python3.15.2, exact install command, pipcheck step을 검증했다. image identity는 `sha256:d40394e423ba2d183c23c40d7d2e7b89a20f747ad7fb4b62abcd2c4ba240261e`. history는 해당 recipe와 일치하고 app COPY/ADD가 없다. Config에는 host credentials 또는 application 설정 없이 표준 PATH/LANG/PYTHON_VERSION/PYTHON_SHA256만 있고 declared volumes/ports/entrypoint가 없다.
3. 명시적 Colima context의 host-local Unix socket을 확인하고 아래 fresh container에서 execution record의 저장된 stdlib/package import script를 그대로 독립 실행했다. 기존 DB/container/service를 사용하거나 재시작하지 않았다.

`docker --context colima run --rm --pull never --network none --read-only --cap-drop ALL --security-opt no-new-privileges -e PYTHONDONTWRITEBYTECODE=1 --entrypoint python sha256:d40394e423ba2d183c23c40d7d2e7b89a20f747ad7fb4b62abcd2c4ba240261e -c <execution record runtime_script>`

Exit **0**, stderr empty. 실제 결과:

- Python3.15.2 / installed distributions **104**.
- `pip check` exit **0**, `No broken requirements found.`
- httpx, firebase_admin, fastapi, pydantic, sqlalchemy, redis, celery, PIL, psycopg2, bcrypt의 **10 imports 성공**.
- Firebase initialized apps **0**. provider init/send 또는 DB connect를 호출하는 script가 아니다. `--network none`, no host mounts/ports, no forwarded credential env, no app source 조건이다.
- canonical package name/version 전체104 graph가 새 author runtime, 이전 독립 검증 graph와 정확히 일치한다. exact26 direct pins도 모두 설치 버전과 일치하며 resolved.txt 전체104 pins와 같다.
- 독립 stdout raw SHA256는 **29f5a027b6c21b6dda727b153a24bedb2abc5ce502eae2a1d4c5b18132dc922b**로 author runtime.json과 byte까지 같다. stderr SHA256는 empty-file digest다.

Module import/pipcheck는 HTTP/API 동작, provider 전송, 인증/ORM 통합, host/native ABI 전체 또는 Python3.15 공식 지원을 뜻하지 않는다. provider/credential 전역 audit counters를 설치한 실행은 아니므로 그런 전체 counter를 새로 증명했다고 주장하지 않는다. 초기화된 Firebase 앱0 및 실행 script/격리 조건을 확인한 것이다.

## 기존 검증 연결 및 current decision

- decision activationEvidence의 spec `ba05de63ef24832b87ee0859b433bf35e5c70d949a6326c1233f86df2ad572f8`, plan `a6b5e785d05aa060cd92d266bbbbee736ef264b3a6ac4ff54662296a53e99e8f`는 실제 bytes와 일치한다. 현재 별도 `/root/supero_independent_review`의 report는 각각 approved98/blockers0이며 해당 artifact hashes를 포함한다. 이는 attributed artifact-readiness gate 기록 확인이며 이번 실제 qualification의 근거를 대신하지 않는다.
- decision JSON은 명시적 operator intermediate decision이고 ownerApprovalClaimed=false를 유지한다. 적용 범위 U0/U1, metadata/resolution 재조회 U1/U4/U9, HTTPX0.28.1 retained와 latest0.29 BLOCKED, no override/unreleased SDK, no deployment/credential 권한 확대 조건이 보존되어 있다.
- prior verified native closure/native-plugins/package-audit/selected Dart lock bytes는 16660632 검토에서 변하지 않았다. 이전32-package closure/50 native declarations/51 public archives 및234 hosted lock/notice 추적 검증을 이 새 Python recipe와 혼동하지 않는다.
- 업데이트된 SHA256SUMS **35 entries 전부 일치**. result/freeze-status는 기존 G0 baseline safety 성공, 전체 backend FAIL, native/provider/API 미실행, Syncfusion CONDITIONAL/RIGHTS UNVERIFIED, U9 whole-latest 제한을 유지한다. G0가 Python3.11 기존 baseline에서 검증되었다는 한계도 이전 독립 보고대로 유효하다. 새 Python3.15 package import 성공으로 G0 application runtime 또는 G2를 새로 승인하지 않는다.

## 고정 대상 hash

| 대상 | raw SHA-256 |
|---|---|
| evidence/freeze-v3/python-compatible.Dockerfile | 1adfd54146f738f1d4ae831d0b39808805d80e09a215586e1850ee650722aa07 |
| evidence/freeze-v3/python-compatible-build.txt | 5da6d9a14f062d682aec75bea55428b6bdf8ef516bd965b9f69cd3576e9979e0 |
| evidence/freeze-v3/python-compatible-execution.json | ea19e65b96bc55313307368f36bf1a5e10c7b61bece64471cfd043ba2833d55b |
| evidence/freeze-v3/python-compatible-requirements.txt | a8763d4136f43ae4d98c0c6eb0454a252ea132423fdd31cdc749a355480f664f |
| evidence/freeze-v3/python-compatible-resolved.txt | 93d02d1784a7ac20f7a97ae31e68e009190e8a0cc5223d985bfa258e2c1b50e2 |
| evidence/freeze-v3/python-compatible-runtime.json | 29f5a027b6c21b6dda727b153a24bedb2abc5ce502eae2a1d4c5b18132dc922b |
| evidence/freeze-v3/python-compatible-runtime-stderr.txt | e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855 |
| evidence/freeze-v3/SHA256SUMS | 5ed7523f307b3cda06e23efa8a8dfe6cf7f23aa58ca8f5121da692a7e8962a7a |
| httpx-operator-decision.json | 29a096ab59c554b81d61125ccac9b817f753137f49b7ce5a5dc3c30435008c72 |
| freeze-status.md | 2cac6421585047af9eddb999d32f5a72dcbcdb0219196eda3079aa7b4dd14404 |
| result.md | bdea19d603587fb0efb78f2a6f135bf2152766580bfe36de4f33e4573806e51a |
| spec-validation.yaml | 74b6937096b79205b687ab6dad823c4be16a29d902b9a15b428ea1d8a2e97310 |
| plan-validation.yaml | b3d3a660971438a37fa321dad5ca317b7c9e1556e3bec21916484bb6d3679550 |

## 독립 실행 증거 및 한계

새 독립 증거는 `/tmp`에만 저장했다:

| 파일 | raw SHA-256 |
|---|---|
| /tmp/supero-u0-explicit-image-inspect.json | 888b0387487d4a8c5fb567d533fb5e445ae516957272a0c6f6f1768b1dca1e57 |
| /tmp/supero-u0-explicit-independent-execution.json | d6bb0f2d99e4d0c9780621a0703c3ff80c583e01743abf4ed0095b0294164c1c |
| /tmp/supero-u0-explicit-independent-runtime.json | 29f5a027b6c21b6dda727b153a24bedb2abc5ce502eae2a1d4c5b18132dc922b |
| /tmp/supero-u0-explicit-independent-stderr.txt | e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855 |

독립 clean build/install을 다시 하지 않았다. 이미지 provenance/history와 author build 출력을 확인한 뒤 실제 격리 package/import/pipcheck를 독립 재실행했다. 외부 metadata/advisory 재조회, native compile, focused product tests, API/app/DB/provider/device 실행은 하지 않았다. 라이선스 권리나 owner waiver를 추론하지 않았다. 기존 source/task/queue/PR/gate 상태를 변경하지 않았고 merge/deployment도 하지 않았다. 평가 파일이 바뀌면 해당 변경 bytes를 다음 독립 검토에 포함해야 한다.
