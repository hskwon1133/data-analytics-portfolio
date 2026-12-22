# Forecast Lab 화면 정의서

## 목적
승수·순위 확률 변화와 가정 검증.

## 화면 구성
예상승수 P10/P50/P90 / 1~5위 exact vs cumulative / top5 / 전주 run 비교 / Base·Downside·Upside.

## 데이터 계약
forecast_run, forecast_team, target_snapshot, variable_event. 공통 응답: as_of, dataset_version, source_ref, status, sample_count(해당 시). 기본 season=2027, team=한화, 날짜 미입력 시 마지막 정상 갱신 기준.

## 사용자 동작
시점 비교, 시나리오 선택, 가정/seed/모델 버전 확인.

## 예외 및 표시 상태
모델 미검증, 잔여 일정 부족, 시나리오와 official 구분. 모든 예측과 가상 예시는 명확히 표시한다.

## 검수 기준
해당 필터로 데이터가 일관되게 갱신되고 출처·기준일을 확인할 수 있다. 결측/권한 오류는 적절한 상태 메시지를 보여준다. 관련 데이터가 실제 검증되기 전 허위 성과를 표시하지 않는다.

상위 문서: [UI 설계](../08_ui_design.md) · [KPI 기준](../04_kpi_definition.md) · [데이터 모델](../03_data_dictionary.md).

## v0.3 확장: Historical Replay
2026 cutoff 기준 모델/오차/검증 여부 비교, Actual vs 가상 시나리오 분리, 모델 미검증 확률 미표시. 2027 Live로 mode 전환. API09~12, [API](../13_api_function_spec.md) · [확장 와이어프레임](replay_strategy_extensions.md) · [검증 프로토콜](../10_2026_backtest_protocol.md).
