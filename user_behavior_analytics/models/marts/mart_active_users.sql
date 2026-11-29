-- 기간별 활성 사용자 수 (DAU / WAU / MAU).
-- 활성 = 그 기간에 참여 세션이 1개 이상인 사용자.
-- WAU·MAU는 DAU를 더하지 않고 기간마다 user_pseudo_id를 다시 중복 제거한다.
-- 주는 일요일 시작(BigQuery WEEK 기본값).

with engaged_sessions as (

    select
        user_pseudo_id,
        session_date
    from {{ ref('int_ga4__sessions') }}
    where is_engaged_session = 1

),

data_range as (

    select
        min(session_date) as min_date,
        max(session_date) as max_date
    from {{ ref('int_ga4__sessions') }}

),

periods as (

    select 'day' as period_type, session_date as period_start, session_date as period_end, user_pseudo_id
    from engaged_sessions

    union all

    select
        'week',
        date_trunc(session_date, week),
        date_sub(date_add(date_trunc(session_date, week), interval 1 week), interval 1 day),
        user_pseudo_id
    from engaged_sessions

    union all

    select
        'month',
        date_trunc(session_date, month),
        last_day(session_date, month),
        user_pseudo_id
    from engaged_sessions

),

aggregated as (

    select
        period_type,
        period_start,
        period_end,
        count(distinct user_pseudo_id) as active_users -- 기간별 활성 사용자 수
    from periods
    group by period_type, period_start, period_end

)

select
    a.period_type,
    a.period_start,
    a.active_users,
    -- 기간 전체가 데이터 범위 안에 들어와야 완전한 기간이다.
    -- 이 데이터에서는 하루치만 있는 마지막 주(2021-01-31 시작)만 false가 된다.
    (a.period_start >= r.min_date and a.period_end <= r.max_date) as is_complete_period
from aggregated as a
cross join data_range as r  -- 기간 전체가 데이터 범위 안에 들어와야 완전한 기간이다.


