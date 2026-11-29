{{ config(materialized='table') }}

-- GA4 이벤트를 1행 = 1이벤트로 정제한다.
-- 기간: README 지표 정의의 데이터 기간(2020-11-01 ~ 2021-01-31)
-- is_engaged는 이벤트 단위 값이다. 세션 참여 여부(세션 이벤트 중 하나라도 1)는 이 모델을 읽는 쪽에서 session_key로 묶어 판정한다.

with source as (

    select *
    from {{ source('ga4', 'events') }}
    where _TABLE_SUFFIX between '20201101' and '20210131'

),

renamed as (

    select
        parse_date('%Y%m%d', event_date) as event_date,
        timestamp_micros(event_timestamp) as event_ts,
        event_name,
        user_pseudo_id,
        (
            select ep.value.int_value
            from unnest(event_params) as ep
            where ep.key = 'ga_session_id'
        ) as ga_session_id,
        -- session_engaged는 문자 '1'/'0'과 숫자 1이 섞여 있다 (analyses/README.md 참고)
        (
            select coalesce(ep.value.string_value, cast(ep.value.int_value as string))
            from unnest(event_params) as ep
            where ep.key = 'session_engaged'
        ) as session_engaged_raw
    from source

)

select
    event_date,
    event_ts,
    event_name,
    user_pseudo_id,
    ga_session_id,
    concat(user_pseudo_id, '-', cast(ga_session_id as string)) as session_key,
    if(session_engaged_raw = '1', 1, 0) as is_engaged
from renamed
