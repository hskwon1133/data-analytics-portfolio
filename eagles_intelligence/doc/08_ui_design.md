# 08. UI 디자인 / 화면 및 컴포넌트 기준

디자인 방향: 밝은 중립 배경, 다크 차콜 내비게이션, 한화 연상 오렌지 강조. 별도 브랜드 공식 자산 없이 데이터 중심 독자적 웹 UX. Figma 목업의 숫자는 가상 예시로 표시한다.

| 토큰 | 값 (제안) |
|---|---|
| Background | #F4F5F7 |
| Surface | #FFFFFF |
| Ink | #20242B |
| Muted | #626B78 |
| Brand | #E86621 |
| Risk | #B8423B |
| Opportunity | #217A59 |
| Watch | #996217 |
| Border | #DCE1E7 |
| Font | Noto Sans KR |
| Typography | 30/24 title, 16 body, 14 label, 12 caption |
| Space/radius | 4·8·12·16·24·32, radius 8/12 |

## 구조 및 상태
Sidebar, Topbar(시즌/기준일/갱신 상태), KPI Card, chart, Data Table, status badge, filter, alert, evidence drawer, snapshot comparison, empty state. 재사용 컴포넌트의 hover/focus/disabled, 가상 데이터 라벨, tooltip과 대상 지표 정의 링크를 고려한다.

브라우저 구현은 Django Templates + static HTML/CSS/JavaScript로 시작한다. 차트 라이브러리는 후보 비교 후 확정. URL별 template·view·ORM queryset/read service 분리, 프론트엔드 파일을 templates/static으로 관리. 나중에 별도 SPA 필요 시 API 계약과 디자인 컴포넌트 재사용.

## 주요 페이지
- [Overview](screens/overview.md): 현재 순위, 승률, 예상 승수, 5강 확률, 1~5위 Target Gap, 주간 변화 및 주요 리스크
- [League & Target](screens/league-target.md): 10개 구단 순위, 역사적 rank target, 필요 잔여 승률, Gap
- [Team Performance](screens/team-performance.md): 공격·선발·불펜·수비, 기간별 비교 및 리그 평균
- [Player Monitor](screens/player-monitor.md): 등번호·소속 이력, 선수별 상태/성적/보직, 증거
- [Bullpen Lab](screens/bullpen-lab.md): 역할별 가용성, 최근 7일 워크로드, 제구와 접전 지표
- [Forecast Lab](screens/forecast-lab.md): 승수 분포, 목표 순위별 확률, 버전/시나리오 및 설명
- [Risk & Opportunity](screens/risk-opportunity.md): 변수 등록, 근거, 신뢰도, 대응안, 상태/수정 이력
- [Weekly Business Review](screens/wbr.md): 목표 대비 실제, 예측 편차, 주요 원인/조치/다음 주
- [Data Center](screens/data-center.md): 수집 원천, 배치 run 상태, 오류·누락, CSV 입력/내보내기

UI 시안은 실제 데이터 연동·반응형 동작을 증명하지 않는다. 구현 완료 후 데이터 계약 및 접근성 검증을 별도로 진행한다.
