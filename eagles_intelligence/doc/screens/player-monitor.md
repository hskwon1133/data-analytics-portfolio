# Player Monitor 화면 정의서

## 목적
선수별 가용성과 롤링 성과 확인.

## 화면 구성
등번호·선수 ID·포지션·소속/등록 이력 / 주요 KPI / 보직/사건.

## 데이터 계약
player, roster_history, player_game, variable_event. 공통 응답: as_of, dataset_version, source_ref, status, sample_count(해당 시). 기본 season=2027, team=한화, 날짜 미입력 시 마지막 정상 갱신 기준.

## 사용자 동작
선수/포지션 검색, 상세 모달, 출처 조회.

## 예외 및 표시 상태
동명이인, 기록 없음/미확인, 등록 변경. 모든 예측과 가상 예시는 명확히 표시한다.

## 검수 기준
해당 필터로 데이터가 일관되게 갱신되고 출처·기준일을 확인할 수 있다. 결측/권한 오류는 적절한 상태 메시지를 보여준다. 관련 데이터가 실제 검증되기 전 허위 성과를 표시하지 않는다.

상위 문서: [UI 설계](../08_ui_design.md) · [KPI 기준](../04_kpi_definition.md) · [데이터 모델](../03_data_dictionary.md).

