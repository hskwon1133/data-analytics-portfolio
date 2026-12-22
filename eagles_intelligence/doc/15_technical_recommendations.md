# 15. 보완 기술 및 개발 품질 권고

## MVP 필수와 추가 후보
| 기술/계획 | 추천 단계 | 이유 |
|---|---|---|
| Docker Compose + pinned env | 필수 | 재현 가능한 개발, web/db/airflow 분리, health checks 및 secrets 외부화 |
| Django ORM, migrations, auth/CSRF + JSON views | 필수 | 스키마·권한·화면·API를 단일 서비스로 유지 |
| PostgreSQL schemas, constraints/indexes, transaction | 필수 | staging/core/mart, batch/version/account 분리 및 검증 |
| Airflow LocalExecutor 계열 로컬 구성(호환성 확인 후 확정) | 필수 후보 | 예정 배치와 replay 및 scenario DB queue; Celery/Redis 불필요 |
| Python NumPy / pandas / scikit-learn / SciPy | 단계적 | 벡터 연산, 피처, 설명 가능한 통계·ML, 분포 및 성능 평가. SQL 적합 집계는 PostgreSQL 우선 |
| Chart.js 또는 Apache ECharts 중 하나 | UI MVP 후보 | 시계열, 순위 확률, heatmap, 비교 차트; 채택 전 라이선스/접근성 검토 |
| pytest / pytest-django + 단위·통합 테스트 | 필수 | 날짜 cutoff, KPI, W-L, API, scenario lifecycle 회귀 검증 |
| 데이터 품질 SQL assertions + schema checks | 필수 | DB 제약 및 배치 gate; 복잡해질 때 Great Expectations/dbt tests 도입 검토 |
| OpenAPI 3.1 + contract test | API 구현 시 | API 기능서를 개발 계약/테스트로 연계; schema 파일의 CI 일치 확인 |
| Ruff / type hints / GitHub Actions | 필수 후보 | 코드 품질, 테스트/마이그레이션 검증 자동화, 비밀 및 원천 데이터 미커밋 |
| Playwright | UI 후반 후보 | 대표 플로우 및 모바일 회귀 테스트 |
| structured logs + run_id/request_id + health check | 필수 | 데이터 최신성·실패 추적 및 API/배치/모델 관측 |
| pg_dump/restore 리허설 | 운영 전 | 재현 및 손실 대응. 백업 보관 정책/권한 |
| model registry 최소형(DB) | 필수 | 모델/코드 commit, 데이터 입력 버전·seed, 예측 스냅샷 추적. MLflow는 모델 수/실험량 증가 시만 검토 |
| Redis/Celery/FastAPI/Kafka/별도 SPA | MVP 제외 | 개인 운영/일별 배치에 불필요. 병목과 요구사항 근거 발생 시 검토 |

모든 제품 버전은 호환성 확인 후 pin, 실제 부하/라이선스/접근조건 확인 전 선택 확정 아님. 기존 스택 유지.

## 빠진 계획 보완
1. **Source registry 및 데이터 계약:** 필드 granularity, 사용자 권한·수집 범위, 데이터 정정/일정 이력 및 observed_at 수집 여부, legal/usage 검토. 데이터 출처 불일치 발생 시 quarantine 및 비교 보고서.
2. **입력 데이터의 변경 이력:** 선수 등번호/팀/보직/공개 가용성 SCD2 또는 유효기간, 경기 schedule version; 과거 replay는 그 때의 알려진 상태 사용.
3. **Baseline promotion / monitoring:** 데이터 gate와 모델 gate 분리, 성능 개선 불충족 시 기준 모델/마지막 정상 예측 유지, 예측 발표 시점과 실제/가상/정정 구분. M0→M1→M2 단계적 검증.
4. **시나리오 요청 관리:** DB lease/idempotency/timeout/retry, 실행수+리소스 제한, paired seed, 요청 상태 확인. Airflow는 모델 배치/wrapping 담당; Django는 계산 작업을 동기 처리하지 않음.
5. **모니터링 및 복구:** run log/lineage, UTC 저장+KST 표시, user id audit, 알림(운영 이후), 복구 테스트 및 버전 롤백. 초기에는 로컬 로그와 Django Data Center로 충분.
6. **운영/UX 품질:** 미확정·결측·stale·검증전 상태, accessible color/text, 모바일 주요 KPI. 전략 설명은 표본과 근거를 동반. 성능/서빙 최적화는 대표 데이터 실측 전 과도한 캐시/분산 시스템 도입 금지.

## 다음 구현 우선순위
P0: 데이터 feasibility, 샘플 검증 및 2026 replay용 원천 계약 → P1: Docker/DB/Django/Airflow 기반 → P2: 실제/KPI/목표 API 및 UI → P3: 모델 백테스트·시나리오·경쟁팀 전략/API → P4: 예정 배치/운영 관측/2027 WBR.

[API 기능서](13_api_function_spec.md) · [Mermaid 흐름도](14_workflow_pipeline.md).
