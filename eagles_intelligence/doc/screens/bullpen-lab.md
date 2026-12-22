# Bullpen Lab 화면 정의서

## 목적
접전 및 불펜 과부하 리스크 확인.

## 화면 구성
현재 역할별 뎁스 / 최근 7일 투구수·연속일·휴식 / K-BB%와 ERA / 리드 수성률.

## 데이터 계약
roster_history, player_game, metric_snapshot. 공통 응답: as_of, dataset_version, source_ref, status, sample_count(해당 시). 기본 season=2027, team=한화, 날짜 미입력 시 마지막 정상 갱신 기준.

## 사용자 동작
투수/보직 필터, 워크로드 기간 조절, R&O 등록.

## 예외 및 표시 상태
볼넷·상대타자 수 미제공, 미확인 보직. 모든 예측과 가상 예시는 명확히 표시한다.

## 검수 기준
해당 필터로 데이터가 일관되게 갱신되고 출처·기준일을 확인할 수 있다. 결측/권한 오류는 적절한 상태 메시지를 보여준다. 관련 데이터가 실제 검증되기 전 허위 성과를 표시하지 않는다.

상위 문서: [UI 설계](../08_ui_design.md) · [KPI 기준](../04_kpi_definition.md) · [데이터 모델](../03_data_dictionary.md).

