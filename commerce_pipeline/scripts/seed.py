"""commerce_pipeline 가짜 데이터 생성 스크립트.

sql/01_schema.sql 의 테이블 7개에 재현 가능한(random.seed(42), Faker.seed(42)) 가짜 데이터를 넣는다.

- customers 200명 / products 50개 / orders 1,000건
- app_events: 세션 단위 흐름
    [click_banner] → view_product(1~5개)
      → add_to_cart → (treatment만) view_recommendation → [추천상품 add_to_cart] → purchase
      → click_buy_now → purchase
      → 이탈
  purchase 이벤트는 주문에 담긴 상품마다 1행씩, 주문 시각과 같은 시각으로 남긴다.
  app_events.order_id 는 purchase 이벤트에만 해당 orders.order_id 를 넣고, 나머지 이벤트는 NULL.
  비로그인(customer_id NULL) 세션은 둘러보기만 하고 구매하지 않는다.
- experiments: 'cart_recommendation' 1개, 고객 200명을 control/treatment 100명씩 배정
- order_items.unit_price 는 INSERT ... SELECT 로 products.price 를 그대로 복사
- 주문마다 products.stock 차감(취소 주문은 재고를 돌려놓은 것으로 보고 차감하지 않음)
- 인기 상품 쏠림: 상품별 노출 가중치를 Zipf(1/rank) 분포로 준다

실험의 "정답"(시뮬레이션에 넣은 효과)은 TREATMENT_EFFECT 상수에 있다.
나중에 분석 결과가 이 값을 얼마나 복원하는지 비교할 수 있다.

실행:
    DATABASE_URL="dbname=shop" .venv/bin/python commerce_pipeline/scripts/seed.py
DATABASE_URL 이 없으면 libpq 기본값(PGHOST, PGUSER 등 환경변수)과 dbname=shop 으로 접속한다.
주의: 실행할 때마다 7개 테이블을 TRUNCATE ... RESTART IDENTITY 한 뒤 다시 채운다.
"""

import os
import random
import uuid
from datetime import datetime, timedelta

import psycopg2
from faker import Faker
from psycopg2.extras import execute_values

SEED = 42

N_CUSTOMERS = 200
N_PRODUCTS = 50
N_ORDERS = 1_000

# 시간은 NOW()를 쓰지 않고 고정해서 매번 같은 데이터가 나오게 한다.
SIGNUP_START = datetime(2026, 1, 1)
SIGNUP_END = datetime(2026, 2, 28, 23, 59, 59)
CATALOG_CREATED_AT = datetime(2025, 12, 1, 9, 0, 0)
WINDOW_START = datetime(2026, 3, 1)  # 실험·이벤트·주문 기간
WINDOW_END = datetime(2026, 5, 31, 23, 59, 59)

EXPERIMENT_NAME = "cart_recommendation"

# 세션 흐름 확률
P_BANNER = 0.15            # 세션 시작 시 배너 클릭
P_ANONYMOUS = 0.10         # 비로그인 세션 비율
P_TO_CART = 0.35           # 상품 조회 후 장바구니 경로
P_TO_BUY_NOW = 0.10        # 상품 조회 후 바로구매 경로
P_BUY_NOW_PURCHASE = 0.80  # 바로구매 클릭 → 결제 완료
P_CART_PURCHASE = {"control": 0.50, "treatment": 0.50}

# treatment 효과: 장바구니 추천 노출 → 일부가 추천 상품을 담고, 결제 전환도 조금 오른다.
TREATMENT_EFFECT = {
    "cart_purchase_lift": 0.06,  # 장바구니 경로 결제 확률 0.50 → 0.56
    "p_add_recommended": 0.25,   # 추천 노출 후 추천 상품을 장바구니에 담을 확률
}
P_CART_PURCHASE["treatment"] += TREATMENT_EFFECT["cart_purchase_lift"]

P_CANCEL = 0.05
POPULARITY_EXPONENT = 1.0  # Zipf 지수. 클수록 상위 상품 쏠림이 심하다.

CATEGORIES = {
    "패션": (["반팔 티셔츠", "후드 집업", "와이드 데님", "니트 가디건", "롱 원피스", "캔버스 스니커즈"], (15_000, 89_000)),
    "뷰티": (["수분 크림", "선크림", "클렌징 폼", "립 틴트", "비타민 세럼"], (8_000, 45_000)),
    "식품": (["견과류 믹스", "드립백 커피", "그릭 요거트", "닭가슴살 세트", "유기농 그래놀라"], (5_000, 35_000)),
    "생활": (["극세사 수건", "규조토 발매트", "섬유 탈취제", "주방 세제", "수납 바구니"], (4_000, 30_000)),
    "디지털": (["무선 이어폰", "보조배터리", "USB-C 케이블", "블루투스 키보드", "스마트워치 밴드"], (9_000, 159_000)),
    "홈인테리어": (["무드등", "암막 커튼", "러그", "쿠션 커버", "벽시계"], (12_000, 99_000)),
}
NAME_PREFIX = ["베이직", "프리미엄", "데일리", "슬림", "오가닉", "클래식", "미니", "에센셜", "소프트", "모던"]

# 시간대별 접속 가중치(0~23시). 저녁 피크.
HOUR_WEIGHTS = [1, 0.5, 0.3, 0.2, 0.2, 0.3, 0.6, 1.2, 1.8, 2, 2, 2.2,
                2.6, 2.4, 2, 2, 2.1, 2.3, 2.8, 3.4, 3.8, 3.9, 3.2, 2]


def rand_between(start: datetime, end: datetime) -> datetime:
    sec = int((end - start).total_seconds())
    return start + timedelta(seconds=random.randint(0, sec))


def rand_session_start() -> datetime:
    day = WINDOW_START + timedelta(days=random.randrange((WINDOW_END - WINDOW_START).days + 1))
    hour = random.choices(range(24), weights=HOUR_WEIGHTS)[0]
    return day.replace(hour=hour, minute=random.randrange(60), second=random.randrange(60))


def step(t: datetime, lo: int = 5, hi: int = 120) -> datetime:
    """다음 이벤트까지 lo~hi초 경과."""
    return t + timedelta(seconds=random.randint(lo, hi))


def make_customers(fake: Faker) -> list[dict]:
    rows = []
    for _ in range(N_CUSTOMERS):
        created = rand_between(SIGNUP_START, SIGNUP_END)
        rows.append({"name": fake.name(), "email": fake.unique.email(), "created_at": created})
    rows.sort(key=lambda r: r["created_at"])  # 가입 순서대로 customer_id 부여
    return rows


def make_products() -> list[dict]:
    rows, used = [], set()
    cats = list(CATEGORIES)
    while len(rows) < N_PRODUCTS:
        cat = cats[len(rows) % len(cats)]
        items, (lo, hi) = CATEGORIES[cat]
        name = f"{random.choice(NAME_PREFIX)} {random.choice(items)}"
        if name in used:
            continue
        used.add(name)
        price = round(random.randint(lo, hi), -2)  # 100원 단위
        rows.append({
            "name": name,
            "category": cat,
            "price": price,
            "stock": random.randint(1_000, 2_000),  # 넉넉한 초기 재고
        })
    return rows


def build_sessions(customer_ids, product_ids, popularity, variant_of):
    """주문이 N_ORDERS건이 될 때까지 세션을 만든다. 세션 시각은 무작위라 멈추는 시점이 시간 분포를 왜곡하지 않는다."""
    # 고객별 활동량 편차(헤비 유저 / 라이트 유저)
    activity = [random.lognormvariate(0, 0.8) for _ in customer_ids]
    sessions, n_orders = [], 0

    def pick_products(k, exclude=()):
        chosen = []
        while len(chosen) < k:
            p = random.choices(product_ids, weights=popularity)[0]
            if p not in chosen and p not in exclude:
                chosen.append(p)
        return chosen

    while n_orders < N_ORDERS:
        anonymous = random.random() < P_ANONYMOUS
        cust = None if anonymous else random.choices(customer_ids, weights=activity)[0]
        t = rand_session_start()
        sid = str(uuid.UUID(int=random.getrandbits(128), version=4))
        events = []

        def log(name, pid=None):
            events.append((cust, sid, name, pid, t))

        if random.random() < P_BANNER:
            log("click_banner")
            t = step(t, 2, 15)

        viewed = pick_products(random.choices([1, 2, 3, 4, 5], weights=[30, 28, 20, 13, 9])[0])
        for pid in viewed:
            log("view_product", pid)
            t = step(t, 10, 180)

        purchase = None
        r = random.random()
        if not anonymous and r < P_TO_CART:
            variant = variant_of[cust]
            cart = random.sample(viewed, random.randint(1, min(2, len(viewed))))
            for pid in cart:
                log("add_to_cart", pid)
                t = step(t, 5, 60)
            if variant == "treatment":
                rec = pick_products(1, exclude=cart)[0]
                log("view_recommendation", rec)
                t = step(t, 3, 30)
                if random.random() < TREATMENT_EFFECT["p_add_recommended"]:
                    log("add_to_cart", rec)
                    cart.append(rec)
                    t = step(t, 5, 60)
            if random.random() < P_CART_PURCHASE[variant]:
                purchase = cart
        elif not anonymous and r < P_TO_CART + P_TO_BUY_NOW:
            pid = random.choice(viewed)
            log("click_buy_now", pid)
            t = step(t, 20, 120)
            if random.random() < P_BUY_NOW_PURCHASE:
                purchase = [pid]

        order = None
        if purchase:
            for pid in purchase:
                log("purchase", pid)  # 같은 시각, 상품별 1행
            order = {
                "customer_id": cust,
                "ordered_at": t,
                "items": [(pid, random.choices([1, 2, 3], weights=[75, 18, 7])[0]) for pid in purchase],
            }
            n_orders += 1
        sessions.append({"start": events[0][4], "events": events, "order": order})

    sessions.sort(key=lambda s: s["start"])
    return sessions


def order_status(ordered_at: datetime) -> tuple[str, datetime]:
    """(status, updated_at). 기간 끝 무렵 주문은 아직 배송 전 상태로 둔다."""
    if random.random() < P_CANCEL:
        return "cancelled", ordered_at + timedelta(hours=random.randint(1, 48))
    age = WINDOW_END - ordered_at
    if age < timedelta(days=1):
        return "paid", ordered_at
    if age < timedelta(days=3):
        return "shipped", ordered_at + timedelta(hours=random.randint(12, 30))
    return "delivered", ordered_at + timedelta(days=random.randint(2, 4), hours=random.randint(0, 12))


def main() -> None:
    random.seed(SEED)
    Faker.seed(SEED)  # Faker는 자체 난수 생성기를 써서 따로 고정해야 한다
    fake = Faker("ko_KR")

    customers = make_customers(fake)
    products = make_products()

    dsn = os.environ.get("DATABASE_URL", "dbname=shop")
    conn = psycopg2.connect(dsn)
    try:
        with conn, conn.cursor() as cur:  # 전체를 한 트랜잭션으로. 실패 시 전부 롤백
            cur.execute(
                "TRUNCATE experiment_assignments, experiments, app_events, order_items, "
                "orders, products, customers RESTART IDENTITY CASCADE"
            )

            customer_ids = [r[0] for r in execute_values(
                cur,
                "INSERT INTO customers (name, email, created_at, updated_at) VALUES %s RETURNING customer_id",
                [(c["name"], c["email"], c["created_at"], c["created_at"]) for c in customers],
                fetch=True,
            )]
            product_ids = [r[0] for r in execute_values(
                cur,
                "INSERT INTO products (name, category, price, stock, created_at, updated_at) VALUES %s RETURNING product_id",
                [(p["name"], p["category"], p["price"], p["stock"], CATALOG_CREATED_AT, CATALOG_CREATED_AT) for p in products],
                fetch=True,
            )]

            # 인기 순위는 product_id와 무관하게 섞어서 정한다
            ranks = list(range(1, N_PRODUCTS + 1))
            random.shuffle(ranks)
            popularity = [1 / (rk ** POPULARITY_EXPONENT) for rk in ranks]

            # 실험: 고객을 섞어서 정확히 반반 배정. 기존 고객 전원을 실험 시작 시점에 배정
            cur.execute(
                "INSERT INTO experiments (name, description, start_date, end_date, created_at, updated_at) "
                "VALUES (%s, %s, %s, %s, %s, %s) RETURNING experiment_id",
                (EXPERIMENT_NAME, "장바구니 화면 상품 추천 노출 실험 (treatment: 추천 노출)",
                 WINDOW_START, WINDOW_END, WINDOW_START - timedelta(days=7), WINDOW_START - timedelta(days=7)),
            )
            experiment_id = cur.fetchone()[0]
            shuffled = customer_ids[:]
            random.shuffle(shuffled)
            half = len(shuffled) // 2
            variant_of = {c: ("control" if i < half else "treatment") for i, c in enumerate(shuffled)}
            execute_values(
                cur,
                "INSERT INTO experiment_assignments (experiment_id, customer_id, variant, assigned_at) VALUES %s",
                [(experiment_id, c, variant_of[c], WINDOW_START) for c in customer_ids],
            )

            sessions = build_sessions(customer_ids, product_ids, popularity, variant_of)

            # 주문은 시간순으로 처리: 주문 생성 → 단가는 products.price 복사 → 재고 차감
            for s in sessions:
                o = s["order"]
                if o is None:
                    continue
                status, updated_at = order_status(o["ordered_at"])
                cur.execute(
                    "INSERT INTO orders (customer_id, status, ordered_at, updated_at) "
                    "VALUES (%s, %s, %s, %s) RETURNING order_id",
                    (o["customer_id"], status, o["ordered_at"], updated_at),
                )
                order_id = cur.fetchone()[0]
                o["order_id"] = order_id
                for pid, qty in o["items"]:
                    cur.execute(
                        "INSERT INTO order_items (order_id, product_id, quantity, unit_price, created_at, updated_at) "
                        "SELECT %s, product_id, %s, price, %s, %s FROM products WHERE product_id = %s",
                        (order_id, qty, o["ordered_at"], o["ordered_at"], pid),
                    )
                    if status != "cancelled":  # 취소 주문은 재고 복구된 것으로 간주
                        cur.execute(
                            "UPDATE products SET stock = stock - %s, updated_at = %s WHERE product_id = %s",
                            (qty, o["ordered_at"], pid),
                        )

            # app_events.order_id 가 orders 를 참조하므로 주문을 먼저 넣고 이벤트를 넣는다
            execute_values(
                cur,
                "INSERT INTO app_events (customer_id, session_id, event_name, product_id, order_id, event_time) VALUES %s",
                [
                    (cust, sid, name, pid, s["order"]["order_id"] if name == "purchase" else None, t)
                    for s in sessions
                    for (cust, sid, name, pid, t) in s["events"]
                ],
                page_size=1_000,
            )

            n_events = sum(len(s["events"]) for s in sessions)
            print(f"customers={len(customer_ids)} products={len(product_ids)} "
                  f"sessions={len(sessions)} app_events={n_events} orders={N_ORDERS}")
    finally:
        conn.close()


if __name__ == "__main__":
    main()
