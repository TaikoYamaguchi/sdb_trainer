# 독립 검토 1차 결과

Reviewer session: /root/supero_independent_review (작성 세션과 분리, fork_turns=none).
검토 대상: PR #4, commit 50193fdf10a4436c4b55cd517895773297859a9a.
판정: changes_requested. 파일/PR/task 상태 수정 없이 정적 검토.

## Findings

1. P1 / blocker: U2는 flutter test/G3 Android와 빈 suite 금지를 요구하지만 최소 테스트 작성 책임이 없고 기능 회귀는 후행 U4에 배정되어 있다. U2 최소 의미 있는 테스트와 부분 G3 종료 조건을 정의하고 전체 G3와 구분할 것.
2. P2 / blocker: parse_history.py와 dataparse.ipynb에 pandas 사용이 정적으로 확인되지만 79개 inventory와 U0 freeze에는 누락되고 보조 경로의 담당 단계/검증/제외 조건도 없다. 별도 보조 의존성 inventory와 U0 책임/완료 조건을 명시할 것.
3. P2 / blocker: ELK 중간 경로를 후속 조사로 미뤘으나 공식 가이드는 최신 8.19.x를 거쳐 9.5.7로 이동하도록 요구한다. 8.14.3 → 최신 8.19.x → 9.5.7을 명시하고 exact patch/digest만 freeze 단계에서 확정할 것.

## 독립 rubric

| dimension | total_spec_validate | phase_plan_validate |
|---|---:|---:|
| correctness /30 | 27 (보조 의존성·ELK 조사 −3) | 27 (U2 테스트 선행·ELK −3) |
| contracts /25 | 24 (보조 경로 계약 −1) | 23 (U2 부분 gate·보조 책임 −2) |
| failure_handling /20 | 20 | 20 |
| testability /15 | 14 (모바일 부분 gate −1) | 12 (U2 테스트 책임 −3) |
| scope /10 | 10 | 10 |
| 합계 | 95; needs_revision; blockers 2 | 92; needs_revision; blockers 3 |

검토 파일 SHA-256:
- total spec: 9d57c054f0a98975950339becf707b327c54b252efe05958549230264396570c
- phase plan: e2c9fe84708f53a0c3002a87de26d44619c09933554d8a527e53a44673fce53e

근거: 전체 명세 :51,53,121, 단계 계획 :11,52–56,70–76,113; supero_data_hub/parse_history.py:1,3 및 notebook imports. [Elastic 공식 가이드](https://www.elastic.co/docs/deploy-manage/upgrade/prepare-to-upgrade) 확인.

한계: 관련 diff·원본 설정·테스트를 정적으로 대조했으며 PlaySpec snapshot 전체 행별 감사는 하지 않음. 주요 Python/Nginx/PostgreSQL/Flutter 공식 후보는 재확인. 웹 도구 오류로 79개 pub.dev/PyPI 후보를 독립 재조회하지 못했으므로 전체 정확성 승인 아님. 설치·테스트·DB 접근·서비스 기동 없음.

기존 자체 평가 97/98은 독립 검증을 대체하지 않는다. 기존 완료 task는 engine에서 재개할 수 없어 공식 API로 후속 total-plan task를 생성해 독립 검증 이력을 이어간다. 기존 기록은 삭제/수정하지 않는다.
