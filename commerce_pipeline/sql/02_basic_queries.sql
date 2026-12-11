--sql01 주문 상태(status)별 주문 건수
select status
	, count(order_id) order_cnt
from public.orders
group by status  ; 

--paid	6
--shipped	18
--cancelled	54
--delivered	922

--sql02.매출(quantity × unit_price) 상위 5개 상품의 이름과 매출액 (취소 주문은 빼고)
select p.category 
    ,  a.product_id
    ,  p.name as product_name
	,  sum(a.quantity*unit_price) gmv
from public.order_items a
join public.products p  on a.product_id  = p.product_id 
join public.orders b on a.order_id = b.order_id
where b.status != 'cancelled'
group by 1,2,3
order by gmv desc
limit 5;

--뷰티	8	프리미엄 수분 크림	10732800.00
--디지털	11	미니 보조배터리	6970000.00
--디지털	23	베이직 무선 이어폰	6968000.00
--뷰티	32	오가닉 립 틴트	4792900.00
--패션	19	미니 캔버스 스니커즈	3687600.00


--sql03.실험 그룹(control/teratment)별 고객수와 주문건수
select ea.variant
, count(distinct ea.customer_id) as customer_cnt 
, count(distinct o.order_id) as order_cnt
from experiment_assignments ea 
left join orders o  on ea.customer_id = o.customer_id  and o.status <> 'cancelled'
group by 1

--control	100	453
--treatment	100	493