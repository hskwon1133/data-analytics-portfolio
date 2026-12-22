# Eagles Intelligence 2027

한화이글스 중심 KBO 데이터 모니터링 및 Dynamic Rolling Forecast 포트폴리오 프로젝트.

> **상태: 기획 및 설계 단계 (v0.3)**. 2026년 KBO 상대전적 기반 집계 반사실 시뮬레이션(E00) 완료. 실제 경기 단위 데이터 파이프라인, 백테스트 모델, API·서비스는 미구현. 검증 전 표시값은 실제 예측 결과가 아니다.

## 목차

- [프로젝트 개요](#프로젝트-개요)
- [기술 스택](#기술-스택)
- [아키텍처](#아키텍처)
- [디렉터리 구조](#디렉터리-구조)
- [작업 구성안 및 문서](#작업-구성안-및-문서)
- [화면별 정의서](#화면별-정의서)
- [개발 로드맵](#개발-로드맵)
- [2026 실험 및 2027 실행](#2026-실험-및-2027-실행)
- [API 및 파이프라인](#api-및-파이프라인)
- [데이터 및 실행 환경](#데이터-및-실행-환경)

## 프로젝트 개요
Actual + Target + Risk & Opportunity → Rolling Forecast → Weekly Review. 기록 조회뿐 아니라 경기력, 선수 변경·가용성, 팀 전략·감독 운용, 일정 변수를 고려한다. 목표는 과거 1~5위 승수·승률과 필요 잔여 승률을 관리하고 시즌 예상 승수·순위 분포·가을야구 확률을 검증 가능한 방식으로 제공하는 것이다.

## 기술 스택
- **Docker Compose:** 개발 환경 분리 및 재현 가능한 컨테이너 운영
- **Django:** 웹·ORM·관리자·인증·조회 서비스
- **PostgreSQL:** core/staging/mart, 변수와 Forecast snapshot
- **Apache Airflow:** 데이터 배치 DAG, 의존성, 검증·재시도·백필 (설계 예정)
- **Frontend:** Django Templates, HTML/CSS/JavaScript 및 차트 라이브러리(선정 예정)
- Python, SQL, Git/GitHub, Figma. 초기 Celery/FastAPI는 제외, 별도 SPA는 필요 시 재검토.

## 아키텍처
```mermaid
flowchart LR
 S[공개 원천 / 승인 CSV] --> A[Airflow DAG]
 A --> Q[정제 및 품질 검증]
 Q --> P[(PostgreSQL)]
 P --> M[Target / Forecast]
 M --> P
 P --> D[Django]
 D --> U[Browser Dashboard]
 U --> W[WBR / Variable Master]
 W --> D
```

## 디렉터리 구조
```text
eagles_intelligence/
├── README.md
├── doc/
│   ├── 01_project_plan.md
│   ├── 02_data_pipeline.md
│   ├── 03_data_dictionary.md
│   ├── 04_kpi_definition.md
│   ├── 05_forecast_model.md
│   ├── 06_risk_opportunity.md
│   ├── 07_ux_design.md
│   ├── 08_ui_design.md
│   ├── 09_development_roadmap.md
│   ├── 10_2026_backtest_protocol.md
│   ├── 11_simulation_strategy_lab.md
│   ├── 12_2027_execution_plan.md
│   ├── 13_api_function_spec.md
│   ├── 14_workflow_pipeline.md
│   ├── 15_technical_recommendations.md
│   └── screens/                  # 기존 9개 화면 + 확장 와이어프레임
├── airflow/                      # DAG 구현 예정
├── backend/                      # Django 프로젝트 예정
├── db/                           # SQL·모델 설계 예정
├── forecast/                     # 모델 및 백테스트 예정
├── frontend/                     # Django templates/static 계획
├── infra/                        # Docker Compose/Dockerfile 계획
└── tests/                        # 단위·통합·모델·UI 검증 예정
```

## 작업 구성안 및 문서

| 문서 | 핵심 구성 | 상태 |
|---|---|---|
| [01. 프로젝트 기획서](doc/01_project_plan.md) | 문제 정의, 범위, 기능 요구사항 | 초안 |
| [02. 데이터 파이프라인 및 Docker](doc/02_data_pipeline.md) | Airflow DAG, Docker 구성, 품질 처리 | 초안 |
| [03. 데이터 모델 및 기준정의서](doc/03_data_dictionary.md) | ERD, 스키마, 데이터 품질 | 초안 |
| [04. KPI 및 Target 기준](doc/04_kpi_definition.md) | 지표 산식, 목표 승수와 필요 승률 | 초안 |
| [05. Dynamic Rolling Forecast](doc/05_forecast_model.md) | 가용성·전략 변수, 승수·순위 확률, 백테스트 | 초안 |
| [06. Variable Master / R&O](doc/06_risk_opportunity.md) | 사건·근거·시나리오·WBR | 초안 |
| [07. UX 설계](doc/07_ux_design.md) | IA, 사용자 플로우, 상태 처리 | 초안 |
| [08. UI 디자인](doc/08_ui_design.md) | 디자인 토큰, 페이지별 동작 | 초안 |
| [09. 개발 로드맵](doc/09_development_roadmap.md) | 단계별 개발 및 완료 기준 | 초안 |
| [10. 2026 실험 및 백테스트](doc/10_2026_backtest_protocol.md) | 시간순 검증·가상 상대전 실험 E00 | E00 완료 / 후속 계획 |
| [11. Simulation & Strategy Lab](doc/11_simulation_strategy_lab.md) | 14개 실험 축, 경쟁팀·전력·시리즈 전략 | 초안 |
| [12. 2027 실행 계획](doc/12_2027_execution_plan.md) | 사전 검증 및 시즌 운영 WBR | 초안 |
| [13. API 기능서](doc/13_api_function_spec.md) | 17개 경로/20개 HTTP 동작·계약·오류·권한 | 초안 |
| [14. Flow & Pipeline](doc/14_workflow_pipeline.md) | Mermaid 시스템·DAG·API·전략 흐름 | 초안 |
| [15. 기술 보완](doc/15_technical_recommendations.md) | 테스트·데이터 품질·모델 운영·CI | 초안 |

## 화면별 정의서
- [Overview](doc/screens/overview.md): 시즌 현황을 한 화면에 요약
- [League & Target](doc/screens/league-target.md): 1~5위 목표를 객관적 기준으로 비교
- [Team Performance](doc/screens/team-performance.md): 성과 편차와 원인 후보 탐색
- [Player Monitor](doc/screens/player-monitor.md): 선수별 가용성과 롤링 성과 확인
- [Bullpen Lab](doc/screens/bullpen-lab.md): 접전 및 불펜 과부하 리스크 확인
- [Forecast Lab](doc/screens/forecast-lab.md): 승수·순위 확률 변화와 가정 검증
- [Risk & Opportunity](doc/screens/risk-opportunity.md): 변수 발생·근거·영향·대응 관리
- [Weekly Business Review](doc/screens/wbr.md): 매주 Target vs Actual vs Forecast 회고
- [Data Center](doc/screens/data-center.md): 수집 데이터 누락·실패·정정 확인

- [Replay / Rival Strategy / API Data Center 확장 와이어프레임](doc/screens/replay_strategy_extensions.md): 기존 3개 메뉴 확장 시안

## 개발 로드맵
1. 원천·스키마 검증.
2. Docker/Django/PostgreSQL/Airflow 로컬 개발 환경.
3. 배치 파이프라인 및 데이터 검증·KPI mart.
4. UI MVP와 목표 관리·WBR.
5. Rolling Forecast 모델 및 리그 시뮬레이션.
6. 운영 자동화·모델 검증·배포.

## 2026 실험 및 2027 실행
- 2026년 검증 시즌: 2026 이전 시즌 학습/검증 및 2026 time-cutoff replay. 전체 경기 단위 기록 수집 가능 여부 먼저 확인.
- 첫 집계 실험(E00): 실제 57승에서 동일한 가상 73승이어도 직접 경쟁팀 경기 결과에 따라 6위/5위가 다르게 나온다. 고정 결과 산술 비교이며 2027 예측이나 실현 가능성은 아님.
- 2027년 운영 시즌: daily actual/rolling forecast, weekly WBR, 경쟁 시리즈 전 대응안, 가용성/부하/상대/일정/전술 조합 실험. 가을야구, 상위3위, 정규시즌 1위 목표 시나리오. 포스트시즌 우승은 별도 확장.

## API 및 파이프라인
Django 내부 JSON API 17개 경로, 20개 method+path (GET 15 / POST 3 / PATCH 2). 서버 렌더링과 부분 갱신, 세션·CSRF·권한 및 버전 관리. Scenario POST는 DB 요청만 등록하고 Airflow poll DAG가 처리하며 상태는 GET 조회. 외부 KBO API가 존재하거나 허용된다고 가정하지 않음. [API 기능서](doc/13_api_function_spec.md), [Mermaid 흐름도](doc/14_workflow_pipeline.md), [품질·기술 보완](doc/15_technical_recommendations.md).

## 데이터 및 실행 환경
데이터 소스는 KBO 공식 공개 기록 및 구단 발표 등 허용된 원천을 우선한다. 사용 조건 및 수집 범위 확인 전 데이터셋을 포함하지 않는다. 원본·개인정보·인증 정보·.env 파일은 커밋하지 않는다. 실행 가능한 compose.yml과 소스 코드는 데이터 스키마 및 환경 설계 확정 후 작성할 예정이다.
