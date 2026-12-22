# Risk & Opportunity 화면 정의서

## 목적
변수 발생·근거·영향·대응 관리.

## 화면 구성
변수 ID/분류/대상/효력·인지 일자/출처/신뢰도/상태/영향 영역.

## 데이터 계약
variable_event, source_record, forecast_run. 공통 응답: as_of, dataset_version, source_ref, status, sample_count(해당 시). 기본 season=2027, team=한화, 날짜 미입력 시 마지막 정상 갱신 기준.

## 사용자 동작
등록/승인/수정/상태 변경, 첨부 링크, 대응안.

## 예외 및 표시 상태
근거 미확인, 중복, 승인 전 model 반영 금지. 모든 예측과 가상 예시는 명확히 표시한다.

## 검수 기준
해당 필터로 데이터가 일관되게 갱신되고 출처·기준일을 확인할 수 있다. 결측/권한 오류는 적절한 상태 메시지를 보여준다. 관련 데이터가 실제 검증되기 전 허위 성과를 표시하지 않는다.

상위 문서: [UI 설계](../08_ui_design.md) · [KPI 기준](../04_kpi_definition.md) · [데이터 모델](../03_data_dictionary.md).

