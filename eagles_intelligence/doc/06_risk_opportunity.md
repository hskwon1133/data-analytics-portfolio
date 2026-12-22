# 06. Variable Master / Risk & Opportunity

## 변수 레지스트리
| 필드 | 의미 |
|---|---|
| variable_id | 고유 ID |
| category | availability, roster, performance, strategy, manager, schedule, environment |
| entity | team_id, player_id, game_id 등 |
| effective_at / observed_at | 사건 영향 시작 / 정보 입수 시각 |
| evidence | 원천 URL, 공시·보도 날짜, 근거 내용 |
| fact_class | 확인 사실, 보도, 분석 가설 |
| confidence | confirmed/reported/hypothesis; 모델 신뢰도와 구분 |
| impact_area | 선발, 불펜, 타선, 수비, 포수 뎁스 등 |
| assessment | Watch/Risk/Opportunity/Closed, 영향도·발생 가능성 근거 |
| response | 대체 선수/보직/일정 대응 가설 |
| model_effect | 검증된 계수 또는 시나리오 가정, 전후 Forecast run |
| updated_at / supersedes | 변경 이력과 이전 사건 ID |

## 기본 리스크(예시, 확인 상태 아님)
- 신규 외인 적응 실패: 상대별 구위/제구/이닝, 가용 대체 선발
- 재활 선수 복귀 지연: 공식 등록 및 공개 상태만, 베이스 전력에 무리하게 포함하지 않음
- 불펜 제구·연투: 최근 7일 투구 수/K-BB%/역할별 뎁스, 대체 필승조
- 포수 뎁스: 등록 상태와 출전 분포, 배터리 운영 변화
- 타선 구성: 출루/장타·수비, 상대 유형에 따른 타순
- 감독 운용: 점수차·상대·휴식일을 고려한 보직/투수 교체/대타 빈도; 성향 자체가 원인임을 단정하지 않음

## 시나리오
Base = 확인된 가용 전력과 검증 모델. Downside = 추가 공백·부진 조건. Upside = 복귀·성장·보직 안착 가설. 각 변경은 사용자가 근거와 가정을 기록. 확정 사건이 아니면 공식 Forecast에 임의 가산하지 않는다.

## WBR 연결
Actual vs Target vs 지난 Forecast -> 주요 변화·원인 후보 -> R&O -> 차주 모니터링 지표/대응안 -> Forecast 업데이트 이력. 대응안과 실제 결과를 별도 보존하고 사후 평가, 시즌 중 잘못된 원인 가설 수정.
