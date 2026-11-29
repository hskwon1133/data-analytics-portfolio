-- 퍼널 보조 지표 (README 지표 정의): 구매자 중 add_to_cart 없이 구매한 사용자.
-- open 퍼널은 단계를 건너뛴 경우를 드러내지 않으므로 규모를 따로 본다.
-- 같은 기간 안에서 add_to_cart 이벤트가 한 번도 없는 구매자를 센다.

with user_period as (

    select 'month' as period_type, date_trunc(event_date, month) as period_start, user_pseudo_id,
        max(if(event_name = 'purchase', 1, 0)) as did_purchase,
        max(if(event_name = 'add_to_cart', 1, 0)) as did_add_to_cart
    from {{ ref('stg_ga4__events') }}
    group by 1, 2, 3

    union all

    select 'all', (select min(event_date) from {{ ref('stg_ga4__events') }}), user_pseudo_id,
        max(if(event_name = 'purchase', 1, 0)),
        max(if(event_name = 'add_to_cart', 1, 0))
    from {{ ref('stg_ga4__events') }}
    group by 1, 2, 3

)

select
    period_type,
    period_start,
    countif(did_purchase = 1) as purchasers,
    countif(did_purchase = 1 and did_add_to_cart = 0) as purchasers_without_cart,
    safe_divide(countif(did_purchase = 1 and did_add_to_cart = 0), countif(did_purchase = 1)) as share_without_cart -- 구매자 중 add_to_cart 없이 구매한 사용자의 비율
from user_period
group by period_type, period_start
