-- 구매 퍼널 (README 지표 정의: 사람 기준, 단계 순서 무관 open 퍼널).
-- 단계별 users = 그 기간에 해당 이벤트를 1회 이상 한 사용자 수. 앞 단계를 했는지는 따지지 않는다.
-- 그래서 뒤 단계 users가 앞 단계보다 많을 수 있다(conv_from_prev > 1).
-- period_type: month(월별), all(전체 기간 2020-11-01 ~ 2021-01-31)

with steps as (

    select 1 as step_order, 'view_item' as step_name union all
    select 2, 'add_to_cart' union all
    select 3, 'begin_checkout' union all
    select 4, 'purchase'

),

step_events as (

    select
        e.user_pseudo_id,
        e.event_date,
        s.step_order,
        s.step_name
    from {{ ref('stg_ga4__events') }} as e
    inner join steps as s
        on e.event_name = s.step_name

),

step_users as (

    select
        'month' as period_type,
        date_trunc(event_date, month) as period_start,
        step_order,
        step_name,
        count(distinct user_pseudo_id) as users
    from step_events
    group by 1, 2, 3, 4

    union all

    select
        'all',
        min(event_date) over (),
        step_order,
        step_name,
        users
    from (
        select step_order, step_name, min(event_date) as event_date, count(distinct user_pseudo_id) as users
        from step_events
        group by step_order, step_name
    )

)

select
    period_type,
    period_start,
    step_order,
    step_name,
    users,
    safe_divide(users, lag(users) over (partition by period_type, period_start order by step_order)) as conv_from_prev, -- 앞 단계 대비 전환율, open funnel이라 1을 넘을 수 있음.
    safe_divide(users, first_value(users) over (partition by period_type, period_start order by step_order)) as conv_from_first  -- 첫 단계(view_item) 대비 전환율
from step_users
