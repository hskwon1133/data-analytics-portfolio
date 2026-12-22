# 13. Internal JSON API 기능서

**v0.3 | 17개 경로, HTTP method+path 기준 20개 동작(조회 15, 등록 3, 수정 2). Django 단일 서비스, 구현 전 명세.**

## 범위 및 원칙
브라우저는 Django Templates/JS를 이용하고 아래 API는 화면 부분 갱신과 입력, 실험 상태 조회에 사용한다. 별도의 FastAPI/Celery/SPA 서버 불필요. Django JSON views로 시작(필요 시 DRF 검토). Django sessions/login/admin/정적 서빙과 내부 scheduled job/health endpoint는 제품 API 개수에 포함하지 않는다. 외부 수집 원천은 별도이며 KBO 공개 웹 기록과 허용된 CSV부터 검증; 공식 외부 API·무제한 크롤링 권한을 가정하지 않는다.

## 기능 목록
공통 prefix `/api/v1`; 아래 경로는 상대 경로(끝 slash 정책 구현 시 고정). ID는 내부 PK(opaque string), 팀 ID는 코드 매핑, 선수는 등번호가 아닌 player_id. season과 team_id는 검증. GET은 조회만.

| ID | Method | 경로 | 필수/주요 요청 | 주요 응답 | 화면 |
|---|---|---|---|---|---|
| API01 | GET | /overview | season, team_id, as_of | W/L/T, rank, PCT, RS/RA, expected_wins, target_gap, top5_p, risk_summary | Overview |
| API02 | GET | /league/standings | season, as_of | 10팀 경기/scores/순위/GB, schedule state | League |
| API03 | GET | /league/targets | season, team_id, ranks=1..5, as_of, baseline_window? | rank별 승수/승률 분위, 필요 승률, remaining, GAP, dynamic rank threshold | League/Overview |
| API04 | GET | /teams/{team_id}/performance | season, as_of, window, split? | batting/pitching/defense, RS/RA, sample_n, 시계열 | Team |
| API05 | GET | /teams/{team_id}/players | season, as_of, role?, cursor? | player_id/name/등번호/유효기간/등록·보직/요약 | Player |
| API06 | GET | /players/{player_id} | season, as_of, window | roster history, game logs, metrics, published status | Player |
| API07 | GET | /teams/{team_id}/bullpen | season, as_of, window | 최근 투구수/연투/리드수성/대체·보직, sample_n | Bullpen |
| API08 | GET | /teams/{team_id}/matchups | season, as_of, opponent_id?, split?, window? | 9팀 상대 W/L/T/RS/RA, 경쟁팀 flag, 잔여 시리즈, direct-game value(검증 시) | League/Strategy |
| API09 | GET | /forecasts | season, as_of, team_id?, run_id?, mode | run metadata, expected wins, P10/P50/P90, rank_p[1..10], cumulative, top5_p, prior delta | Forecast |
| API10 | GET | /experiments | season=2026, cutoff?, model?, experiment_id?, cursor? | replay run, cutoff별 metrics/오차/분할/실험 결과 및 validation status | Historical Replay |
| API11a | GET | /scenarios | season, as_of, cursor? | 시나리오 목록, run status 및 입력 버전 | Forecast |
| API11b | POST | /scenarios | season, cutoff, baseline_run_id, scenario_type, assumptions, idempotency_key | 202, scenario_id, job_status=queued, location | Forecast |
| API12 | GET | /scenarios/{id} | id | QUEUED/RUNNING/SUCCEEDED/FAILED, 비교군/입력/결과/Δ확률·제약·근거 | Forecast |
| API13a | GET | /variables | season, as_of, team_id?, status?, cursor? | event_id, category, source, observed/effective, confidence, version | R&O |
| API13b | POST | /variables | player/team id, category, source, observed_at, effective_at, evidence_status, notes | 201, event_id, version | R&O |
| API14 | PATCH | /variables/{id} | version, 변경 필드, reason | 새 version, audit event, 검증상태 | R&O |
| API15a | GET | /reviews | season, week_start?, team_id?, cursor? | WBR 목록/목표·Actual·Forecast 비교, action/status | WBR |
| API15b | POST | /reviews | team_id, season, week_start, forecast_run_id, actions, notes | 201, review_id, version | WBR |
| API16 | PATCH | /reviews/{id} | version, actions/notes/status, reason | 새 version (audit) | WBR |
| API17 | GET | /data/runs | season?, job_type?, status?, cursor? | ingest/QA/forecast/experiment run 요약·freshness·실패/정정 수 및 코드 | Data Center |

## 공통 입력 및 계약
- `as_of`: ISO8601 시각 및 offset(KST UI, UTC 저장). 누락 시 season의 마지막 정상 published snapshot. cutoff 이후 데이터 사용 금지. 명시한 as_of에 정확히 해당하지 않으면 이전 스냅샷의 실제 기준일을 반환하고 stale/reconstructed 표시. 모드 historical_replay/live/what_if 명시. 2027 시즌 운영 모드와 2026 replay 분리.
- `window`: 7/14/30일 또는 season, 데이터가 실제로 확보되는 값만 허용. cursor pagination 기본 50, 최대 100 (제안); deterministic 정렬 및 stable ID. API03 rank 유효 범위 1..5, API09 확률 0..1(화면에서 %로 변환), 순위 정수, 승률 0..1, 미래·누락은 null(0으로 오인 금지).
- 인증: Django same-origin session, API 권한 확인. GET 조회자, POST/PATCH 작성자(소유/관리자 권한), 운영 Data Center 관리자 범위의 오류 상세 별도. CSRF token, 허용 필드 검증, input size/시나리오 횟수 제한, 민감 인증 정보·raw log 미노출. POST/PATCH 트랜잭션, version 충돌 409.
- 캐시는 입력(as_of, season, team, dataset/run/rules/model_version) 포함 불변 snapshot 기준, 승인된 성공 run만 사용; 정정 후 invalidate/version change. Index·N+1·query count 점검. 기본 API 목표 p95 < 1초 후보(로컬 대표 데이터로 실측해 조정); 시나리오 POST는 등록만, 대량 시뮬레이션은 동기 실행하지 않는다.

### 읽기 응답 예시 (스키마 예시; 실데이터 예측 아님)
```json
{
  "data": {"team_id": "HAN", "wins": 57, "losses": 83, "ties": 4,
    "expected_wins": null, "top5_p": null, "rank_p": null},
  "meta": {"season": 2026, "as_of": "2026-12-22T00:00:00+09:00",
    "mode": "historical_replay", "status": "not_validated", "data_status": "illustrative",
    "dataset_version": null, "model_version": null, "schedule_version": null,
    "rules_version": null, "forecast_run_id": null, "source_refs": [], "sample_n": null,
    "next_cursor": null, "request_id": "example-request"}
}
```
값은 data status별 제공. API09 rank probabilities 제공 가능 시 full 1..10 vector와 합 검증, expected_wins mean과 P50 구분. 누락·표본·검증 상태는 필드별 reason 또는 warnings. WBR에서 run ID 참조 방식으로 재현.

### 시나리오 실행 계약
```json
{"season":2026,"cutoff":"2026-07-01T00:00:00+09:00",
 "baseline_run_id":"example-run","scenario_type":"bullpen_availability",
 "assumptions":[{"feature":"role_available","player_id":"example-player","value":false,
                 "evidence_status":"hypothesis"}],
 "idempotency_key":"example-request-key"}
```
- POST /scenarios는 해당 baseline이 검증/소유/날짜 일치하는지 검사. 입력 직접 코드를 받아 실행하지 않고 whitelist 타입·부하 및 가용성 제약·입력 범위/단위 검사. DB scenario_request에 immutable payload/hash 및 queued 상태 저장. 동일 키/동일 입력은 기존 job, 동일 키/다른 입력 409. 유효 baseline 부재 시 422(실험 미실행).
- Airflow 주기 poll DAG가 queued 요청을 DB row lock/lease로 획득. bounded concurrency, retry 가능한 오류만 재시도, lease 만료 회수, run 단위 결과 원자 갱신, failed 상태 보존. UI GET /scenarios/{id} 간격/백오프로 상태 확인. 요청은 공식 Forecast 수정 금지. 과도한 반복·실행시간 제한.
- 성공 결과: baseline/control_run_id, scenario_run_id, assumptions, feasible, expected_wins/P10/P50/P90, P(top5/top3/rank1), delta_wins/delta_p, sample_N, seed, versions, constraints, evidence, warning. 모델 미검증·입력 미충족 시 결과 null과 이유.

### 오류 / 상태 표준
| HTTP | 의미 |
|---|---|
| 200 | 정상 조회/수정 (데이터 부족은 status=not_available 등 명시) |
| 201 | 리소스 생성 |
| 202 | 시나리오 큐 등록(완료 아님) |
| 400 | 형식/필수 파라미터 오류 |
| 401 / 403 | 인증/권한·CSRF 실패 |
| 404 | 존재하지 않거나 접근 불가한 리소스 |
| 409 | 버전/멱등키 충돌 |
| 422 | 입력은 유효한 형식이나 제약/기준 run/검증 상태 불충족 |
| 429 | 실행/요청 한도 |
| 503 | 정상 데이터/DB 서비스 사용 불가; 가능한 경우 마지막 정상 결과와 stale 표시 |
공통 error code, message, field_errors, request_id 제공. DB/내부 스택트레이스 반환 금지.

## 검수
각 endpoint별 정상/결측·범위·권한·cutoff·동률·스냅샷·pagination·CSRF·version·중복·실패 테스트 작성. OpenAPI 3.1 명세는 실제 Django URLConf 및 schema 대응 후 코드와 CI 검증(현재 문서가 기능 계약, 아직 OpenAPI 파일/구현은 없음).
