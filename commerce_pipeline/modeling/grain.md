# 3일차 그레인 설계

## 설계 원칙
1. 답할 질문 → 2. 그 질문의 한 행(그레인) → 3. 필요한 숫자
- 그레인 = 한 행을 구분하는 기준 컬럼만 (숫자는 넣지 않음)
- 키 = 그레인을 컬럼 이름으로 쓴 것. 키 값이 같은 행이 2개면 그레인이 틀린 것
- 비율은 저장하지 않고 분자·분모로 저장
- 조인 전 그레인 확인, 조인 전후 행 수 비교

## 모델별 그레인

| 모델 | 층 | 답할 질문 | 그레인 (한 행) | 키 | 주요 숫자 |
| --- | --- | --- | --- | --- | --- |
| dim_customers | 디멘션 | - | 고객 1명 | customer_id | - |
| dim_products | 디멘션 | - | 상품 1개 | product_id | - |
| dim_date | 디멘션 | - | 날짜 1일 | dt | - |
| fct_order_items | 팩트 | 무엇을 얼마나 팔았나 | 주문 × 상품 | order_id, product_id | 수량, 금액 |
| fct_events | 팩트 | 언제 누가 어떤 행동을 했나 | 이벤트 1건 | event_id | 없음 (행을 COUNT) |
| int_customer_funnel_daily | 중간 | 고객이 그날 어느 단계까지 갔나 | 날짜 × 고객 × 이벤트 | dt, customer_id, event_name | 없음 (있으면 1행) |
| int_experiment_customer | 중간 | 배정 고객이 실험 기간에 샀나 | 실험 × 고객 | experiment_id, customer_id | 구매 여부(0/1), 매출 |
| mart_funnel_daily | 마트 | 날짜별 퍼널 단계 전환율 | 날짜 × 이벤트 | dt, event_name | 고객 수, 이전 단계 고객 수 |
| mart_experiment | 마트 | A/B 중 어느 쪽 전환율·매출이 높나 | 실험 × variant | experiment_id, variant | 배정 고객 수, 구매 고객 수, 매출 |

## 스타 스키마
- fct_order_items —(customer_id)— dim_customers
- fct_order_items —(product_id)— dim_products
- fct_order_items —(dt)— dim_date

## 헷갈렸던 점
- 그레인에 숫자(고객 수)를 넣음 → 그레인은 기준 컬럼만, 숫자는 주요 숫자 칸
- 컬럼을 많이 넣을수록 그레인이 잘게 쪼개져 팩트와 같아짐 → 마트는 답할 질문 기준으로 굵게
- fct_events 키를 event_name으로 씀 → 같은 이름이 여러 행이라 event_id가 키
- int_experiment_customer가 왜 필요한가 → 배정 이후·종료 전 구매만 세고, 미구매자도 0으로 남겨 분모 유지