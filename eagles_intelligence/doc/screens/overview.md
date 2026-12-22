# Overview 화면 정의서

## 목적
시즌 현황을 한 화면에 요약.

## 화면 구성
현재 순위·승률·Forecast 승수·5강 확률 / target gap 표 / Forecast 추세 / R&O 및 최신성.

## 데이터 계약
season, game_team, target_snapshot, forecast_team, variable_event. 공통 응답: as_of, dataset_version, source_ref, status, sample_count(해당 시). 기본 season=2027, team=한화, 날짜 미입력 시 마지막 정상 갱신 기준.

## 사용자 동작
기준일 선택, KPI 상세 이동, WBR 진입.

## 예외 및 표시 상태
Forecast 미산출, 경기 전, 데이터 지연. 모든 예측과 가상 예시는 명확히 표시한다.

## 검수 기준
해당 필터로 데이터가 일관되게 갱신되고 출처·기준일을 확인할 수 있다. 결측/권한 오류는 적절한 상태 메시지를 보여준다. 관련 데이터가 실제 검증되기 전 허위 성과를 표시하지 않는다.

상위 문서: [UI 설계](../08_ui_design.md) · [KPI 기준](../04_kpi_definition.md) · [데이터 모델](../03_data_dictionary.md).

