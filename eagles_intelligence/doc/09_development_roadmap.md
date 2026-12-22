# 09. 개발 로드맵 및 테스트 계획

| Phase | 목표/작업 | 종료 기준 |
|---|---|---|
| 0. Data feasibility | 원천 공개 범위, 최소 스키마, 역사적 경기/순위, 이용조건 검토 | 샘플 데이터와 필드 매핑 확인 |
| 1. Docker setup | Compose, Django 프로젝트, PostgreSQL migrations/admin, Airflow 로컬 환경 | 재현 가능한 서비스 기동·연결, secrets 제외 |
| 2. Data pipeline | historical backfill, game_daily, staging quality, SQL marts, run log | 중복 무발생/정합성·실패 격리 |
| 3. UI MVP | Overview, League Target, Team, Player, Bullpen, R&O, WBR/Data Center | 필터·N/A·CRUD·모바일 확인 |
| 4. Forecast MVP | 역사적 Target, 단순/득실점 모델, snapshot, 시나리오 | 백테스트/재현성/오차 확인 |
| 5. Playoff probability | 스케줄 공동 시뮬레이션, 1~10위 확률, 불확실성 | 타임컷 검증/확률 합/규정·성능 확인 |
| 6. 운영 | 배치 및 주간 WBR 자동화, 배포 정책/백업/관측 | 실패 재시도, 실제 데이터 최신성, 롤백 검증 |

## 개발 스택 (확정 / 제안)
확정: Docker, Django, PostgreSQL. Airflow 계획: 배치 스케줄/DAG. 제안: Django templates + HTML/CSS/JS, 차트 라이브러리는 선정 후 고정. Celery, FastAPI, 별도 React 서버는 MVP 제외. Django에서 ORM, auth/admin, pages/query services; Airflow에서 수집, 정제, 품질검사, marts, Forecast. 실행 환경 버전은 공식 호환성 확인 후 pin.

## 테스트
- 단위: KPI, 무승부/취소/결측, 이닝 환산, 필요 잔여 승률 0/100% 초과, 선수 ID/이력.
- 데이터: 경기 2팀 정합, 득실 일치, W-L 일치, PK/unique, source validity, date cutoff.
- 통합: Compose web-db, airflow DAG dependency/retry/backfill, idempotence, DB snapshot.
- 모델: 승무패 확률 합=1, 순위 확률 합=1, 상위5 확률 총합≈5(상위5 배정 규정 하), 반복 seed, 시간순 검증, M0 대비.
- UI: 화면별 필터·테이블·CSV, 입력 유효성·권한·수정 기록, stale/unknown/error 상태, 모바일/키보드.
- 배포: env/secret 제외, health check, backup/restore, 외부 DB 미공개, 로그 확인.

## 현재 상태
기획/문서 단계. 실행 가능한 Dockerfile·compose.yml·DAG·Django 코드·DB 마이그레이션은 아직 구현하지 않음. 경기 단위 원천 접근/모델 성능은 미검증. 2026 공식 집계 기록을 이용한 E00 산술 실험만 완료.

## v0.3 상세 계획
Phase 0~2의 2026 데이터 확보/검증 후 실험(E01+) 우선, E00 집계 산술 실험 완료. API 계약 및 테스트, 2026 Replay·Rival Strategy·Data Center 확장, DB queue + Airflow 시나리오 배치 추가. 실제 모델/운영 이전 [2026 백테스트](10_2026_backtest_protocol.md) gate 통과 후 [2027 실행](12_2027_execution_plan.md). [API 기능서](13_api_function_spec.md) · [Mermaid 흐름도](14_workflow_pipeline.md) · [기술/품질 보완](15_technical_recommendations.md).
