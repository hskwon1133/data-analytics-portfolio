# 14. API, 배치 및 운영 흐름도 (Mermaid)

## 시스템 전체
```mermaid
flowchart LR
  subgraph Source["공개·허용된 원천"]
    A["KBO 경기 / 순위 / 기록"]
    B["공식 공시 / 승인 CSV"]
    C["기준 시즌 / 일정 / 규정"]
  end
  subgraph Airflow["Airflow 배치"]
    IN["Ingest / raw audit"]
    ST["Normalize / staging"]
    QA{"Quality gate"}
    CORE["Core 적재 / 정합"]
    MART["KPI / target mart"]
    PRE["Feature snapshot"]
    MOD["Rolling forecast / 공동 시뮬레이션"]
    PUB{"검증 및 publish gate"}
    IN --> ST --> QA
    QA -- 통과 --> CORE --> MART --> PRE --> MOD --> PUB
    QA -- 실패 --> QUAR["Quarantine / run log / retry"]
    PUB -- 실패 --> QUAR
  end
  A --> IN
  B --> IN
  C --> IN
  CORE --> DB[("PostgreSQL core / marts / run metadata")]
  PUB -- 통과 --> DB
  DB --> DJ["Django JSON API / Templates"]
  DJ --> UI["Browser / Dashboard"]
  UI -->|"입력 / scenario POST"| DJ
  DJ -->|"검증 후 요청 저장"| DB
  DB -->|"queued 요청 poll"| SC["Airflow scenario DAG"]
  SC -->|"가정 시뮬레이션 결과"| DB
```

## 2026 Historical replay / 2027 live mode
```mermaid
flowchart TD
  Q["Season / cutoff / mode 선택"] --> M{"모드"}
  M -->|"2026 historical"| H["과거 당시 정보 복원"]
  M -->|"2027 live"| L["최신 정상 actual / confirmed variables"]
  H --> G{"시간 cutoff / 원천 검증"}
  L --> G
  G -->|실패| N["미산출 또는 이전 정상 snapshot"]
  G -->|통과| A["M0 / M1 / 검증된 M2"]
  A --> S["10구단 잔여 일정 공동 샘플링"]
  S --> V{"규정 / 모델 검증 / 수렴"}
  V -->|실패| N
  V -->|통과| R["승수·순위분포·5강확률·목표 GAP"]
  R --> P["Immutable forecast run / API"]
  P --> W["WBR / 경쟁 시리즈 전략 검토"]
```

## Airflow DAG 의존성
```mermaid
flowchart LR
  T["Schedule / manual backfill"] --> F["fetch games / teams / players"]
  T --> E["fetch confirmed events / calendar"]
  F --> I["raw hash / source timestamp"]
  E --> I
  I --> X["normalize / validate IDs"]
  X --> Q{"W-L / score / unique / cutoff QA"}
  Q -->|pass| U["atomic upsert core"]
  Q -->|fail| Z["quarantine / log / retry"]
  U --> K["compute KPI / target"]
  K --> P["feature snapshot / rules version"]
  P --> B["model runs / paired simulation"]
  B --> Y{"validation gate"}
  Y -->|pass| O["publish success run / latest pointer"]
  Y -->|fail| Z
  O --> J["web query / WBR"]
  Z --> J
```
실패 시 latest pointer는 유지; 원천 정정 시 새로운 run. 수집/검증/예측/시나리오 DAG는 분리된 재시도 단위.

## API 조회 및 scenario 비동기 sequence
```mermaid
sequenceDiagram
  actor U as User / Browser
  participant D as Django
  participant P as PostgreSQL
  participant A as Airflow scenario DAG
  U->>D: GET forecasts (season, as_of)
  D->>P: 조회 latest validated snapshot
  P-->>D: data + metadata
  D-->>U: 200 또는 미산출 상태
  U->>D: POST scenarios + assumptions / idempotency
  D->>D: auth / CSRF / constraints / baseline 검증
  D->>P: enqueue immutable request
  D-->>U: 202 + scenario_id
  A->>P: poll / lease queued request
  A->>A: 공동 일정, 조건 비교, 검증
  A->>P: result commit / failed status
  U->>D: GET scenarios/id (backoff polling)
  D->>P: status 및 결과
  D-->>U: queued / running / success / failed
```

## 분석가 전략 흐름
```mermaid
flowchart TD
  A["Actual / Target / Forecast"] --> B{"목표 GAP 또는 위험 신호?"}
  B -->|없음| W["주간 모니터링"]
  B -->|있음| C["경기/투타/선수/상대/일정 분해"]
  C --> D["경쟁 시리즈 및 가설 정의"]
  D --> E["대조군 vs 단일요인 vs 복합 스트레스"]
  E --> F{"데이터 근거·실행 제약·불확실성"}
  F -->|불충족| G["가설 보류 / 자료 수집"]
  F -->|충족| H["ΔP(top5), Δ승수, downside, 경쟁팀 효과 비교"]
  H --> I["실행 후보 및 관찰 지표 WBR 기록"]
  G --> W
  W --> A
  I --> A
```

## 화면 ↔ API ↔ 저장소 매핑
| 화면 | API | 핵심 테이블/mart |
|---|---|---|
| Overview | 01, 03, 09 | game_team / metric_snapshot / target / forecast |
| League / Rival Strategy | 02, 03, 08, 09 | game_team / schedule / matchup_mart / forecast_team |
| Team / Player / Bullpen | 04~07 | player_game / roster_history / performance_mart |
| Forecast / Replay / Scenario | 09~12 | forecast_run / experiment_run / scenario_request |
| Risk & Opportunity | 13~14 | variable_event + version / source_record |
| WBR | 15~16 | weekly_review + actions / references |
| Data Center | 17 | batch_run, quality_result, experiment_run |

[API 기능서](13_api_function_spec.md) · [2026 실험](10_2026_backtest_protocol.md) · [2027 실행](12_2027_execution_plan.md).
