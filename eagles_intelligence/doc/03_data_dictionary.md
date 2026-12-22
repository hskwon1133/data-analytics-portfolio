# 03. 데이터 모델 및 기준정의서 (Data Dictionary)

PostgreSQL 데이터 타입은 제안이다. Django models/migrations에서 PK·FK·unique·index 정의 확정. 타임존은 저장 UTC, 화면 Asia/Seoul.

| 테이블 | Grain / PK | 필수 컬럼 (제안) |
|---|---|---|
| team | team_id | id bigint, code varchar unique, name text |
| season | season_id | year smallint unique, scheduled_games smallint, rules_version text, source_ref |
| player | player_id | id bigint, source_player_key varchar unique, display_name text |
| roster_history | roster_id | player_id FK, team_id FK, season_id FK, uniform_no varchar, position varchar, valid_from/till date, role varchar, source_id FK |
| game | game_id | source_game_key unique, season_id FK, game_date date, home_team_id/away_team_id FK, state enum, completed_at timestamptz null |
| game_team | game_id+team_id | runs_for/against smallint, result W/L/T/null, is_home boolean |
| player_game | game_id+player_id+role | team_id FK, plate_appearances, hit, hr, bb, k, out_count, earned_runs, hits_allowed, bb_allowed, pitches, starter boolean; nullable for unavailable |
| source_record | source_id | url, publisher, published_at, observed_at, raw_hash, classification FACT/REPORT/HYPOTHESIS |
| variable_event | event_id | player_id/team_id, source_id, category, effective_from/to, observed_at, status, confidence, description, supersedes_id |
| manager_game | game_id+team_id | manager_id, starter_pitch_count, starter_outs, bullpen_entries, pinch_hits, steals_attempted, bunts, source_id |
| metric_snapshot | as_of+team_id+metric+window+version | value numeric null, numerator, denominator, sample_count, status, run_id |
| target_snapshot | season_id+rank+version | rank 1..5, historical_period, target_wins, target_win_pct, range_lo/hi |
| forecast_run | run_id | cutoff, input_version, model_version, seed, scenario, created_at, status, reason |
| forecast_team | run_id+team_id | expected_wins numeric, p10/p50/p90, prob_rank_1..10, prob_top5 |
| weekly_review | review_id | season_id, week_start, text, prior_run_id, latest_run_id, version, updated_at |
| ingestion_run | run_id | DAG/task, status, counts, started_at, finished_at, error, input_hash |

```mermaid
erDiagram
 TEAM ||--o{ ROSTER_HISTORY : includes
 PLAYER ||--o{ ROSTER_HISTORY : changes
 SEASON ||--o{ GAME : schedules
 GAME ||--|{ GAME_TEAM : results
 TEAM ||--o{ GAME_TEAM : participates
 GAME ||--o{ PLAYER_GAME : records
 PLAYER ||--o{ PLAYER_GAME : performs
 SOURCE_RECORD ||--o{ VARIABLE_EVENT : evidences
 PLAYER ||--o{ VARIABLE_EVENT : affects
 TEAM ||--o{ VARIABLE_EVENT : affects
 SEASON ||--o{ TARGET_SNAPSHOT : targets
 FORECAST_RUN ||--|{ FORECAST_TEAM : projects
 TEAM ||--o{ FORECAST_TEAM : projected
 TEAM ||--o{ METRIC_SNAPSHOT : monitors
```

## 데이터 품질 기준
이름·등번호로 선수 식별 금지. 등번호/소속은 유효 기간 이력 관리(동명이인 별도 ID). 완료 경기당 정확히 두 팀, 상대 득/실점 일치, W↔L 및 T↔T, 시즌 진행 경기 수와 공식 순위 대조. 취소/예정 경기는 Actual 제외. 투구 이닝은 정수 아웃 수 저장, 5.1을 5.1이닝 실수로 해석하지 말 것. 미확인 수치 null, 0과 분리. 기준일 이후 정보가 모델 입력에 유입되지 않도록 observed_at 필터링.
