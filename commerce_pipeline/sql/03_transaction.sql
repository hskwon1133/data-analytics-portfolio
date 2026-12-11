--트랜잭션의 원자성(Atomicity): 한세트(주문 생성 + 재고 차감)가 되어서 주문생성이 되거나 안되어서 주문생성이 안되거나
--experiment1 트랜잭션 없이 실패시키기 
select stock from products where product_id = 1 ; -- 재고 기억해두기 1060

insert into orders (customer_id, status) values (1, 'pending');

update products set stock = stock - 99999 where product_id = 1; -- check 위반으로 실패!
--SQL Error [23514]: ERROR: new row for relation "products" violates check constraint "products_stock_check" 
--세부 정보: Failing row contains (1, 프리미엄 반팔 티셔츠, 패션, 58300.00, -98939, 2025-12-01 09:00:00, 2026-05-17 19:56:46).

select * from orders order by order_id desc limit 1;

--1006	1	pending	2026-12-11 15:08:21.059	2026-12-11 15:08:21.059
-- 1번 상품이 재고가 1060개인데 99999개를 주문해버리면 -98939로 재고부족이 되어서 check 제약에서 위반이되어 실패가 됨. 때문에 orders 고객 주문 상태가 pending으로 실패 주문이 남음
-- 결론) 유령 주문이 남음

delete from orders where order_id = (select max(order_id) from orders);

--experiment2 트랜잭션으로 묶기 같은 실패를 BEGIN으로 감싸 보기

begin;
insert into orders (customer_id, status) values (1, 'pending');
update products set stock = stock - 99999 where product_id = 1; -- 실패
rollback;
select * from orders order by order_id desc limit 1;

-- 1000	149	paid	2026-05-31 22:08:56.000	2026-05-31 22:08:56.000
-- 재고 수량을 넘는 주문이 들어오면 product stock check 제약에 위반되어 실패가 됨으로 rollback을 하게 되어 실패 주문을 남기지 않음.
-- 결론) 유령 주문이 안남음.

--experiment3 성공케이스

begin;
insert into orders (customer_id, status) values (1, 'pending') returning order_id;
SELECT currval('orders_order_id_seq'), product_id, 2, price FROM products WHERE product_id = 1; -- curval()로 방금 insert한 order_id를 가져오기
update products set stock = stock - 2 where product_id = 1;
commit;
select * from products where product_id = 1;
--1	프리미엄 반팔 티셔츠	패션	58300.00	1058	2025-12-01 09:00:00.000	2026-05-17 19:56:46.000
-- 1060에서 1058개로 재고 2개가 빠졌음을 확인함.
