# 07. UX 설계 및 정보 구조

## IA
Overview / League & Target / Team Performance / Player Monitor / Bullpen Lab / Forecast Lab / Risk & Opportunity / WBR / Data Center.

## 대표 플로우
```mermaid
flowchart LR
 O[Overview] --> T[목표 순위 Gap]
 T --> F[Forecast Lab]
 O --> B[불펜 Risk 상세]
 B --> P[선수별 추세]
 P --> R[변수 근거 기록]
 R --> S[시나리오 저장]
 S --> F
 F --> W[WBR 리뷰]
 D[Data Center] --> O
```

공통 컨트롤: 시즌/기준일/기간/팀, 데이터 갱신 시간, 측정 분모 및 데이터 상태. 실제 수치·예측·가설은 색뿐 아니라 텍스트로 구분. 행 또는 KPI 선택으로 상세 페이지/지표 정의를 조회.

## UX 상태
loading, fresh, stale, missing, insufficient sample, model unavailable, error, empty result. 갱신 실패 시 마지막 정상 기준일 표시; N/A를 0으로 표시하지 않음. 비공개 앱 인증과 읽기/편집 역할. 필터는 URL query 또는 저장된 설정으로 복원.

## 반응형
Desktop 1440px 기준 좌측 내비게이션 + 본문, 12열 그리드. 좁은 뷰포트 내비게이션 축약, KPI 2열/1열, 표 가로 스크롤·정렬, 핵심 경보와 Forecast를 위로 배치. 키보드 포커스·명도 대비 및 차트 대체 표 제공.

각 화면의 세부 요구사항은 [08 UI 설계](08_ui_design.md)와 [화면별 설계](screens/) 참조.
