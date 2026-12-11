DROP TABLE IF EXISTS experiment_assignments CASCADE;
DROP TABLE IF EXISTS experiments CASCADE;
DROP TABLE IF EXISTS app_events CASCADE;
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS customers CASCADE;

CREATE TABLE customers (
  customer_id SERIAL PRIMARY KEY,
  name  VARCHAR(50) NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE products (
  product_id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  category VARCHAR(50),
  price NUMERIC(10,2) NOT NULL CHECK(price >= 0), -- 상품 개당 판매가
  stock INT NOT NULL DEFAULT 0 CHECK(stock >= 0),
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE orders (
  order_id SERIAL PRIMARY KEY,
  customer_id INT NOT NULL REFERENCES customers(customer_id),
  status VARCHAR(20) NOT NULL DEFAULT 'pending',
  ordered_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE order_items (
  order_item_id SERIAL PRIMARY KEY,
  order_id INT NOT NULL REFERENCES orders(order_id),
  product_id INT NOT NULL REFERENCES products(product_id),
  quantity INT NOT NULL CHECK(quantity > 0), -- 취소는 ORDERS 테이블 STATUS 컬럼으로 관리
  unit_price NUMERIC(10,2) NOT NULL CHECK(unit_price >= 0), -- 주문 개당 판매가
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(), 
  UNIQUE(order_id, product_id) -- 테이블 제약: 한 주문에 같은 상품이 중복으로 들어갈 수 없도록
);

CREATE TABLE app_events (
  event_id BIGSERIAL PRIMARY KEY,
  customer_id INT REFERENCES customers(customer_id),
  session_id VARCHAR(50) NOT NULL,
  event_name VARCHAR(50) NOT NULL CHECK(event_name IN ('view_product', 'click_banner', 'click_buy_now', 'add_to_cart', 'view_recommendation', 'purchase')),
  product_id INT REFERENCES products(product_id),
  order_id INT REFERENCES orders(order_id),
  event_time TIMESTAMP NOT NULL DEFAULT NOW()
);
-- Application events table for tracking user interactions and business events
-- update_dt이 없는 이유 : 로그는 immutable data이므로 update_dt가 필요없음(쉽게 설명하면 일어난 사실만 쌓기, update_dt는 사실을 바꾸는 것이므로 로그에는 필요없음)
-- event_name은 이벤트의 종류를 나타내는 컬럼으로, 예를 들어 'viewed_product', 'added_to_cart', 'completed_purchase' 등의 이벤트를 기록할 수 있음.
-- 새 행동이 생길 떄마다 event_name에 새로운 이벤트를 추가하면 됨. 예를 들어, 'wishlist_added', 'review_submitted' 등과 같은 이벤트를 추가할 수 있음.

CREATE INDEX idx_app_events_session_time ON app_events (session_id, event_time);
-- 운영DB에서 app_events 테이블에 대한 조회 성능을 높이기 위해 session_id와 event_time 컬럼에 인덱스를 생성함.
-- DW에서는 session_id와 event_time 컬럼에 인덱스를 생성하지 않음. 이유는 DW에서는 조회 성능보다는 데이터 적재 속도가 더 중요하기 때문임. 인덱스가 있으면 데이터 적재 속도가 느려지기 때문에 DW에서는 인덱스를 생성하지 않음.

CREATE TABLE experiments (
  experiment_id SERIAL PRIMARY KEY,
  name VARCHAR(100) UNIQUE NOT NULL,
  description VARCHAR(255),
  start_date TIMESTAMP NOT NULL,
  end_date TIMESTAMP,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  CHECK (start_date <= end_date) -- 실험 시작일이 종료일보다 늦을 수 없도록 제약 조건 추가
);

COMMENT ON TABLE experiments IS 'A/B 테스트 및 실험을 관리하는 테이블';

CREATE TABLE experiment_assignments (
  assignment_id SERIAL PRIMARY KEY,
  experiment_id INT NOT NULL REFERENCES experiments(experiment_id),
  customer_id INT NOT NULL REFERENCES customers(customer_id),
  variant VARCHAR(50) NOT NULL CHECK(variant IN ('control', 'treatment')),
  assigned_at TIMESTAMP NOT NULL DEFAULT NOW(),
  UNIQUE (experiment_id, customer_id) -- 한 고객이 동일한 실험에 여러 번 참여하지 못하도록 제약 조건 추가
);

  COMMENT ON TABLE experiment_assignments IS '고객이 A/B 테스트에 참여한 정보를 기록하는 테이블';

