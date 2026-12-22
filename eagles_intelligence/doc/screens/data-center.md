# Data Center 화면 정의서

## 목적
수집 데이터 누락·실패·정정 확인.

## 화면 구성
source 목록, 마지막 정상 run, task/DAG status, quality log, CSV import/export.

## 데이터 계약
source_record, ingestion_run, metric_snapshot. 공통 응답: as_of, dataset_version, source_ref, status, sample_count(해당 시). 기본 season=2027, team=한화, 날짜 미입력 시 마지막 정상 갱신 기준.

## 사용자 동작
CSV 검증 preview, 오류 상세, run log 조회, 허용된 재실행 요청.

## 예외 및 표시 상태
권한 없음, 잘못된 CSV, 중복, stale/실패. 모든 예측과 가상 예시는 명확히 표시한다.

## 검수 기준
해당 필터로 데이터가 일관되게 갱신되고 출처·기준일을 확인할 수 있다. 결측/권한 오류는 적절한 상태 메시지를 보여준다. 관련 데이터가 실제 검증되기 전 허위 성과를 표시하지 않는다.

상위 문서: [UI 설계](../08_ui_design.md) · [KPI 기준](../04_kpi_definition.md) · [데이터 모델](../03_data_dictionary.md).

