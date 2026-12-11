-- 1. 조인 함정  : 조인 전 그레인 확인, 조인 전후 행 수 비교 경험


select count(*) from orders ; --1002
select 
	count(*)
from orders o
join order_items oi on o.order_id = oi.order_id
; --1319

--orders cnt : 1002 order_items는 1319개 order테이블은 주문접수에 대한 카운트 / order_item은 주문 접수로 들어온 주문 아이템에 대한 카운트
--orders 그레인: 주문 1건
--order_items 그레인: 주문 1건 안의 상품 1개

	
select 
	o.customer_id 
	, count(*) as cnt_row
	, count(distinct o.order_id) as cnt_orders

from orders o
join order_items oi  on o.order_id  = oi.order_id 
group by 1
order by cnt_row desc
limit 5;

--156	48	31
--149	41	32
--198	39	26
--89	32	23
--87	32	23


-- 문제: 고객별로 "주문 수"와 "총 매출(취소 제외)"을 한 결과에 뽑아보세요
with order_amt as (
	select 
		order_id, 
		sum(quantity*unit_price) as amt 
	from order_items oi
	group by 1
	)

select 
	o.customer_id
	, count(o.order_id) as cnt_orders
	, sum(oa.amt) as gmv

from orders o 
join order_amt oa on o.order_id = oa.order_id
where o.status <> 'cancelled'

group by 1
order by gmv desc 
limit 5;

--156	30	3071000.00
--149	32	2097200.00
--89	22	1910800.00
--188	16	1648700.00
--187	17	1401800.00

--COUNT(*)만 써도 진짜 주문 수가 나와요. 왜? 
--order_item를 테이블에서 order_id로 그룹화해서 매출을 구한 서브쿼리를 order 테이블에 조인을 했으니까.


-- 2. null/count
select 
	count(*) as all_rows
	, count(customer_id) as customer_cnt
	, count(order_id) as order_cnt
	, count(distinct customer_id) as uniq_customer_cnt

from app_events;
-- 14913	13869	1317	199
--all과 cnt_customer 수의 차이는 비가입자 유저가 고객수에는 null로 잡히기 때문에 카운트 되지 않기 때문이고,
--order_id는 purchase에만 order_id 적재되고, uniq_customer는 event 발생때마다 중복으로 잡히는 고객id의 중복을 제거한 실제 고객수
--규칙으로 정리하면 COUNT(*)는 행을 세고, COUNT(컬럼)은 NULL이 아닌 값만 셈


SELECT COUNT(*) FROM app_events WHERE customer_id = NULL; -- 0 
SELECT COUNT(*) FROM app_events WHERE customer_id IS NULL; -- 1044

-- null은 모르는 값이라 참/거짓으로 안잡힘


-- 3. 윈도우 함수·세션 나누기
--고객별 첫 주문 row_number쓰기
select * 
from (
	select 
		customer_id 
		, order_id 
		, ordered_at 
		, row_number() over(partition by customer_id order by ordered_at) as rnk
	from orders 
) a
where rnk = 1
--and to_char(a.ordered_at, 'yyyymm') = '202603'

order by order_id
limit 10;

--188	1	2026-03-01 09:43:16.000	1
--198	2	2026-03-01 11:08:05.000	1
--118	3	2026-03-01 13:49:46.000	1
--66	4	2026-03-01 14:14:02.000	1
--119	5	2026-03-01 16:20:18.000	1
--107	6	2026-03-01 17:49:45.000	1
--15	7	2026-03-01 18:22:24.000	1
--191	9	2026-03-01 19:03:09.000	1
--156	10	2026-03-01 19:46:42.000	1
--49	11	2026-03-01 19:58:50.000	1


-- 3-2. window - lag 함수(같은 그룹에서 바로 앞 행의 값 가져오는 함수)
-- 고객별로 이전 주문 시각과 그 사이 간격을 구하기

select 
	customer_id
	, order_id 
	, ordered_at
	, lag(ordered_at) over(partition by customer_id order by ordered_at) as prv_ordered_at
	, ordered_at - lag(ordered_at) over(partition by customer_id order by ordered_at) as gap -- postgresql은 datediff함수가 없음.
from orders
order by customer_id, ordered_at 
limit 20;

--1	156	2026-03-15 07:10:07.000		
--1	251	2026-03-22 09:42:38.000	2026-03-15 07:10:07.000	7 days 02:32:31
--1	323	2026-03-28 10:15:48.000	2026-03-22 09:42:38.000	6 days 00:33:10
--1	347	2026-03-30 11:10:05.000	2026-03-28 10:15:48.000	2 days 00:54:17
--1	450	2026-04-08 21:56:01.000	2026-03-30 11:10:05.000	9 days 10:45:56
--1	495	2026-04-13 20:54:16.000	2026-04-08 21:56:01.000	4 days 22:58:15
--1	601	2026-04-24 21:43:14.000	2026-04-13 20:54:16.000	11 days 00:48:58
--1	621	2026-04-26 11:50:33.000	2026-04-24 21:43:14.000	1 day 14:07:19
--1	713	2026-05-03 22:19:16.000	2026-04-26 11:50:33.000	7 days 10:28:43
--1	836	2026-05-16 12:31:14.000	2026-05-03 22:19:16.000	12 days 14:11:58
--1	892	2026-05-21 13:37:15.000	2026-05-16 12:31:14.000	5 days 01:06:01
--1	1008	2026-12-11 15:24:35.770	2026-05-21 13:37:15.000	204 days 01:47:20.770812
--1	1010	2026-12-11 15:31:47.980	2026-12-11 15:24:35.770	00:07:12.209348


-- 3-3 30분 이상 공백이면 새 세션 나누기
select *
	, sum(is_new_session) 
		over (partition by customer_id order by event_time) as session_no
from (
select 
	customer_id
	, event_name
	, event_time
	, lag(event_time) over(partition by customer_id order by event_time) as prv_event_time
	, event_time - lag(event_time) over(partition by customer_id order by event_time) as time_gap
	,case 
		when event_time - lag(event_time) over(partition by customer_id order by event_time) > interval '30 minutes' then 1 
		when lag(event_time) over(partition by customer_id order by event_time) is null then 1
		else 0 		end as is_new_session

from app_events 
where customer_id is not null
order by customer_id, event_time
limit 30
)
;

--1	view_product	2026-03-06 14:01:59.000			1	1
--1	view_product	2026-03-06 14:03:56.000	2026-03-06 14:01:59.000	00:01:57	0	1
--1	click_banner	2026-03-12 02:48:35.000	2026-03-06 14:03:56.000	5 days 12:44:39	1	2
--1	view_product	2026-03-12 02:48:42.000	2026-03-12 02:48:35.000	00:00:07	0	2
--1	view_product	2026-03-12 02:50:12.000	2026-03-12 02:48:42.000	00:01:30	0	2
--1	view_product	2026-03-12 02:51:11.000	2026-03-12 02:50:12.000	00:00:59	0	2
--1	view_product	2026-03-12 02:52:42.000	2026-03-12 02:51:11.000	00:01:31	0	2
--1	view_product	2026-03-15 07:03:22.000	2026-03-12 02:52:42.000	3 days 04:10:40	1	3
--1	view_product	2026-03-15 07:03:57.000	2026-03-15 07:03:22.000	00:00:35	0	3
--1	view_product	2026-03-15 07:06:44.000	2026-03-15 07:03:57.000	00:02:47	0	3
--1	click_buy_now	2026-03-15 07:09:10.000	2026-03-15 07:06:44.000	00:02:26	0	3
--1	purchase	2026-03-15 07:10:07.000	2026-03-15 07:09:10.000	00:00:57	0	3
--1	click_banner	2026-03-16 23:22:46.000	2026-03-15 07:10:07.000	1 day 16:12:39	1	4
--1	view_product	2026-03-16 23:22:56.000	2026-03-16 23:22:46.000	00:00:10	0	4
--1	view_product	2026-03-16 23:24:35.000	2026-03-16 23:22:56.000	00:01:39	0	4
--1	view_product	2026-03-18 19:10:21.000	2026-03-16 23:24:35.000	1 day 19:45:46	1	5
--1	view_product	2026-03-18 19:11:40.000	2026-03-18 19:10:21.000	00:01:19	0	5
--1	view_product	2026-03-18 19:13:28.000	2026-03-18 19:11:40.000	00:01:48	0	5
--1	view_product	2026-03-18 19:15:40.000	2026-03-18 19:13:28.000	00:02:12	0	5
--1	view_product	2026-03-19 19:28:34.000	2026-03-18 19:15:40.000	1 day 00:12:54	1	6
--1	view_product	2026-03-21 13:54:55.000	2026-03-19 19:28:34.000	1 day 18:26:21	1	7
--1	view_product	2026-03-21 13:56:35.000	2026-03-21 13:54:55.000	00:01:40	0	7
--1	view_product	2026-03-22 09:40:06.000	2026-03-21 13:56:35.000	19:43:31	1	8
--1	add_to_cart	2026-03-22 09:42:07.000	2026-03-22 09:40:06.000	00:02:01	0	8
--1	view_recommendation	2026-03-22 09:42:29.000	2026-03-22 09:42:07.000	00:00:22	0	8
--1	purchase	2026-03-22 09:42:38.000	2026-03-22 09:42:29.000	00:00:09	0	8
--1	view_product	2026-03-24 13:24:36.000	2026-03-22 09:42:38.000	2 days 03:41:58	1	9
--1	view_product	2026-03-26 23:31:39.000	2026-03-24 13:24:36.000	2 days 10:07:03	1	10
--1	view_product	2026-03-27 21:43:13.000	2026-03-26 23:31:39.000	22:11:34	1	11
--1	click_banner	2026-03-28 10:07:57.000	2026-03-27 21:43:13.000	12:24:44	1	12