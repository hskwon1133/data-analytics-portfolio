# Team Performance 화면 정의서

## 목적
성과 편차와 원인 후보 탐색.

## 화면 구성
공격·선발·불펜·수비 KPI / 누적·7일·28일 / 리그 평균·경기 추세.

## 데이터 계약
game_team, player_game, metric_snapshot. 공통 응답: as_of, dataset_version, source_ref, status, sample_count(해당 시). 기본 season=2027, team=한화, 날짜 미입력 시 마지막 정상 갱신 기준.

## 사용자 동작
영역·기간 선택, 지표 정의·표본 보기.

## 예외 및 표시 상태
누락된 상세 지표, 작은 표본. 모든 예측과 가상 예시는 명확히 표시한다.

## 검수 기준
해당 필터로 데이터가 일관되게 갱신되고 출처·기준일을 확인할 수 있다. 결측/권한 오류는 적절한 상태 메시지를 보여준다. 관련 데이터가 실제 검증되기 전 허위 성과를 표시하지 않는다.

상위 문서: [UI 설계](../08_ui_design.md) · [KPI 기준](../04_kpi_definition.md) · [데이터 모델](../03_data_dictionary.md).

