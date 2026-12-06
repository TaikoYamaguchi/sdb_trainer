# 전체 명세 1차 검토

작성자와 검토자는 동일 에이전트다. 독립 검토를 수행했다는 의미가 아니다.

## Findings (심각도순)

- Blocker: G0는 격리 DB를 요구하지만 import 시 create_all과 request.state.db middleware가 dependency override를 우회하는 것을 어떻게 차단할지 명시하지 않는다. backend/conftest.py는 app.main을 fixture 실행 전에 import한다. 단순히 test URL에 _test를 붙이는 것은 충분하지 않다. 첫 import 전에 격리 DSN을 주입하고 host/name allowlist를 검증하며 모든 session 경로가 같은 격리 대상으로 연결되는 계약이 필요하다. 검증 실패 시 import/test 실행을 중단해야 한다.
- Medium: 필수 Problems 항목은 증거 표와 제안에 흩어져 있어 문제→단계→검증 연결이 불명확하다. 명시적인 문제 목록과 G0–G7 연결을 추가한다.
- Low: 최신 패치·digest 일부 미확정은 명시되어 있고 후속 freeze gate가 있으므로 계획 자체의 blocker는 아니다. 운영 사실과 후보 버전을 구별한 점은 적절하다.

## Risk ledger

엔트리 우회: create_all, middleware/get_db 이중 경로는 발견했으나 안전 계약 보강 필요. 오래된 가정: Next.js 없음과 테스트 응답 불일치를 명시함. 실행 동작은 미검증으로 구분함. 구조 값/파일명: manifests 및 lock 하한과 79개 metadata 항목 일치, 문서 링크 경로 일치. 미래 단계 누출: 구현 변경 없음.

판정: needs_revision. 92/100. 제품 실행·빌드·DB 검증은 수행하지 않았다.
