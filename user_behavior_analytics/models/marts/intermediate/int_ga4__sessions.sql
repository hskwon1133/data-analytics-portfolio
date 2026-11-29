-- 세션 단위 중간 모델. 1행 = 1세션(session_key).
-- 참여 세션 판정(README 지표 정의): 세션 이벤트 중 is_engaged = 1이 하나라도 있으면 참여 세션.
-- GA4는 참여 조건을 채운 뒤의 이벤트부터 1을 붙이므로 세션 전체 이벤트를 보고 판정한다.

select
    session_key,
    any_value(user_pseudo_id) as user_pseudo_id,  -- session_key에 user_pseudo_id가 포함되어 세션 안에서 항상 같다
    min(event_date) as session_date,              -- 세션 첫 이벤트 날짜
    max(is_engaged) as is_engaged_session
from {{ ref('stg_ga4__events') }}
group by session_key
