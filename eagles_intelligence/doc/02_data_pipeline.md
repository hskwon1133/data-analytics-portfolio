# 02. 데이터 파이프라인 및 Docker 아키텍처

## 기술 아키텍처 (후보 서비스 구성)
Docker Compose 기반 로컬 운영. Django(템플릿·인증·관리자·ORM·조회 API), PostgreSQL(서비스 데이터), Airflow(배치 DAG), 프론트엔드(HTML/CSS/JavaScript, 차트 라이브러리). Celery Worker 및 FastAPI는 초기 범위에서 제외한다. 웹 요청에서 대량 수집·시뮬레이션을 직접 실행하지 않는다.

```mermaid
flowchart TD
 A[KBO 공식 공개 기록 / 구단 발표 / 허용 원천] --> B[Airflow: ingest]
 M[관리자 CSV / 수기 입력] --> B
 B --> C[Raw 메타데이터와 파일 해시]
 C --> D[staging 정제 및 ID 매핑]
 D --> E{Data quality}
 E -->|누락/불일치| Q[Quarantine / run log]
 E -->|통과| F[PostgreSQL core]
 F --> G[SQL KPI marts]
 G --> H[Target 및 Forecast 계산]
 V[공개 변수 이벤트 / 승인된 가정] --> H
 H --> I[Snapshot / model run]
 G --> J[Django views / ORM]
 I --> J
 J --> K[Browser UI]
 K --> L[WBR / R&O 기록]
```

## Docker Compose 설계
| 서비스 | 역할 | 비고 |
|---|---|---|
| web | Django 웹/관리자/조회 API, 정적 자산 | 8000 로컬 포트 후보 |
| db | PostgreSQL core/staging/mart, 사용자·WBR | named volume, 외부 공개 금지 |
| airflow | DAG 스케줄 및 실행·로그·재시도 | Airflow 운영 컴포넌트 편성은 선택 버전 공식 문서 확인 후 확정 |
| airflow metadata | 별도 DB/role 또는 별도 인스턴스 | 서비스 테이블과 메타데이터 분리 |

Django migrations가 서비스 DB 스키마의 기준이다. Airflow task는 Django management command 또는 검증된 Python/SQL 모듈을 호출한다. Airflow DB 권한은 필요한 범위로 제한하고 Django와 동일한 비밀 파일을 깃에 포함하지 않는다. DAG 컨테이너와 웹 컨테이너는 동일한 버전의 애플리케이션 코드를 사용한다.

## DAG 후보
| DAG | 선행 조건 | 처리/산출 | 계획 주기 |
|---|---|---|---|
| historical_backfill | 원천 권한, 데이터 계약 | 2022~2026 후보 시즌 | 1회/재실행 |
| game_daily | 확정 경기/일정 원천 | raw→staging→quality→core→marts | 경기일, 확정 이후 |
| roster_event | 공개 발표·승인 | player/roster_history/event | 발생 시 |
| forecast_roll | 경기 mart와 변수 입력 검증 | target, snapshot, probabilities | 경기 갱신 후/주간 |
| weekly_review | 해당 주차 mart/snapshot | WBR 요약 초안 | 주 1회 |
| data_quality | ingest 결과 | run_id/검증/경보 | 매 배치 |

정확한 수집 시간은 원천 공개시각·제공 조건 확인 후 확정한다. 기본 원칙: 멱등 upsert, 동일 source+record+hash 중복 방지, run_id, 데이터 기준시각(as_of), 수집시각(observed_at), 실패 격리·재시도·백필. 일부 원천 실패 시 해당 지표는 stale/unknown 표시, 마지막 정상 결과 보존. 

## 데이터 원천 체크리스트
KBO 공식 기록·공시(경기/순위/등록), 구단 공식 발표(변수), 허용 공개 기록(세부 스탯) 후보. 실제 API 제공 여부·사용허가 미검증. 데이터를 무단 재배포하지 않고 원문/수집 방법과 접근 가능 필드만 문서화. 원본 데이터 CSV, .env, 키 등 커밋 금지.
