# 전체 명세 재검토

작성과 검토는 동일 에이전트가 수행했다. 독립 검토나 제품 실행 검증이 아니다.

## Findings

- 이전 Blocker 해결: G0는 app.main import/pytest collection 전 DSN allowlist 검사, 전체 session 경로 대상 일치, 외부 네트워크 차단, 잘못된 DSN에서 접속·생성·삭제 0회를 요구한다. conftest의 단순 _test 접미사를 명시적으로 불충분하다고 규정한다.
- 이전 Medium 해결: Problems P1–P5와 G0–G7 매핑 추가. 구현은 전혀 추가하지 않았다.
- Low 잔여: SDK exact patch/hash, pgAdmin/Compose 버전 및 이미지 digests는 미확정이다. 후보 freeze가 후속 착수 조건이므로 계획 검토 blocker는 아니다. 레지스트리 metadata는 의존성 solver 검증을 대신하지 않는다.

## Risk ledger

엔트리/우회: main.py create_all, middleware/get_db, worker enqueue, Flutter background handler를 구별하고 cleanup/negative 경로 포함. 오래된 가정: manifest·lock·native toolchain 차이, 응답 테스트 불일치와 CI 부재 확인. 미검증 동작: 모든 실행은 NOT RUN으로 명시. 구조 값/해시: 79개 registry 항목과 package 선언, SDK 하한, 출력 경로 일치; 현재 artifact sha256로 gate 재검증. 스펙과 source problem 경계 일치, 미래 구현 누출 없음.

판정: approved, 97/100. correctness 29/30 (exact patch 일부 미확정), contracts 25/25 (API/상태/DB/session 보존 명확), failure_handling 19/20 (운영 RPO/RTO 수치는 후속 확인), testability 14/15 (실기기 자격·장비 미확인), scope 10/10 (계획 전용). 감점은 계획의 잔여 확인 비용이며 제품 동작 승인 아님.
