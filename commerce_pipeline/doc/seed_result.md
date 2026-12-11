# seed.py 실행 결과

`commerce_pipeline/scripts/seed.py`로 `sql/01_schema.sql`의 테이블 7개에 가짜 데이터를 넣고, 아래 수치는 로컬 PostgreSQL에서 실제로 실행해서 확인한 값이다.

## 실행 방법

```bash
psql -d <DB이름> -f commerce_pipeline/sql/01_schema.sql   # 테이블 생성 (기존 테이블은 DROP)
DATABASE_URL="dbname=<DB이름>" .venv/bin/python commerce_pipeline/scripts/seed.py
```

- `random.seed(42)`와 `Faker.seed(42)`로 고정했다. 날짜도 `NOW()` 대신 고정값을 쓴다.
- 실행할 때마다 테이블 7개를 `TRUNCATE ... RESTART IDENTITY`로 비우고 다시 채운다.
- 같은 스크립트를 두 번 실행해 customers, products, orders+order_items, app_events의 md5 체크섬이 모두 같은 것을 확인했다.

출력:

```
customers=200 products=50 sessions=4136 app_events=14913 orders=1000
```

## 테이블별 건수

| 테이블 | 건수 |
|---|---:|
| customers | 200 |
| products | 50 |
| orders | 1,000 |
| order_items | 1,317 |
| app_events | 14,913 (세션 4,136개, 비로그인 이벤트 1,044건) |
| experiments | 1 (`cart_recommendation`) |
| experiment_assignments | 200 (control 100 / treatment 100) |

## app_events

세션 흐름: `[click_banner] → view_product(1~5개) → add_to_cart 또는 click_buy_now → purchase` 또는 중간 이탈.
treatment 고객은 장바구니에 담은 뒤 `view_recommendation`을 본다.

| event_name | 건수 | order_id 있는 건수 |
|---|---:|---:|
| view_product | 9,989 | 0 |
| add_to_cart | 1,913 | 0 |
| purchase | 1,317 | 1,317 |
| view_recommendation | 661 | 0 |
| click_banner | 635 | 0 |
| click_buy_now | 398 | 0 |

### order_id 연결 검증

`app_events.order_id`는 purchase 이벤트에만 들어가고 나머지는 NULL이다. purchase 이벤트는 주문에 담긴 상품마다 1행씩 남긴다.

| 검증 항목 | 결과 |
|---|---:|
| order_id가 없는 purchase 이벤트 | 0건 |
| purchase가 아닌데 order_id가 있는 이벤트 | 0건 |
| purchase 이벤트의 (order_id, product_id)가 order_items에 없는 경우 | 0건 |
| order_items 행 중 대응하는 purchase 이벤트가 없는 경우 | 0건 |
| purchase 이벤트와 주문의 고객·시각이 다른 경우 | 0건 |
| purchase 이벤트로 연결된 주문 수 | 1,000 / 1,000 |

## 주문·상품

| 항목 | 결과 |
|---|---|
| 주문 상태 | delivered 922, cancelled 54, shipped 18, paid 6 |
| `unit_price`와 `products.price`가 다른 행 | 0건 (`INSERT ... SELECT price FROM products`로 복사) |
| 남은 재고 | 최소 982, 최대 1,969 (초기 재고 1,000~2,000, 취소 주문은 차감하지 않음) |
| 판매 수량 합계 (취소 제외) | 1,653개 |
| 상위 10개 상품(20%)의 판매 수량 비중 | 63.3% |
| 상품별 판매 수량 | 최대 312개, 최소 3개 |

## 실험 (cart_recommendation)

시뮬레이션에 넣은 정답: 장바구니 경로에서 결제로 넘어갈 확률이 control 0.50, treatment 0.56이다(`TREATMENT_EFFECT`). treatment는 추가로 추천 상품을 25% 확률로 장바구니에 담는다.

| variant | 장바구니 세션 | 장바구니 → 결제 비율 |
|---|---:|---:|
| control | 633 | 0.475 |
| treatment | 661 | 0.549 |

이 값은 생성된 데이터를 단순 집계한 것이다. 가설 검정은 하지 않았다(예정).

## 알려진 한계

- 2026-05-31 자정 직전에 시작한 세션이 다음 날로 넘어가서, 실험 종료일(2026-05-31 23:59:59)보다 늦은 이벤트가 4건 있다. 이 시각 이후의 주문은 0건이다.
