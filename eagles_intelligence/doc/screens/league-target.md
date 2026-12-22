# League & Target 화면 정의서

## 목적
1~5위 목표를 객관적 기준으로 비교.

## 화면 구성
10팀 W-L-T/PCT/GB/잔여 경기 / rank별 역사 기준·필요 승률·예상 gap.

## 데이터 계약
game_team, season, target_snapshot, forecast_team. 공통 응답: as_of, dataset_version, source_ref, status, sample_count(해당 시). 기본 season=2027, team=한화, 날짜 미입력 시 마지막 정상 갱신 기준.

## 사용자 동작
목표 순위 변경, 기준 시즌 선택, 정렬/기간 비교.

## 예외 및 표시 상태
역사 데이터 불충분, 목표 수학적으로 불가능, 0경기. 모든 예측과 가상 예시는 명확히 표시한다.

## 검수 기준
해당 필터로 데이터가 일관되게 갱신되고 출처·기준일을 확인할 수 있다. 결측/권한 오류는 적절한 상태 메시지를 보여준다. 관련 데이터가 실제 검증되기 전 허위 성과를 표시하지 않는다.

상위 문서: [UI 설계](../08_ui_design.md) · [KPI 기준](../04_kpi_definition.md) · [데이터 모델](../03_data_dictionary.md).

## v0.3 확장: Rival Strategy
9팀 상대 전적/홈원정/최근 전력/경기 상황, 현재 경쟁팀·잔여 맞대결·다음 시리즈, 직접 경쟁팀 승패 조건별 ΔP(top5) 검증 후 표시. 목표 1/3/5위 선택과 E00 산술 반사실 비교. API02,03,08,09. [전략](../11_simulation_strategy_lab.md) · [확장 와이어프레임](replay_strategy_extensions.md).
