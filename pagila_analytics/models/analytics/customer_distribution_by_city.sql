select
    ci.city_id,
    ci.city_name as city,
    sum(case when cu.is_active then 1 else 0 end)     as active_users,
    sum(case when not cu.is_active then 1 else 0 end) as inactive_users
from {{ ref('stg_city') }} as ci
left join {{ ref('dim_customer') }} as cu on cu.city_id = ci.city_id
group by ci.city_id, ci.city_name
order by inactive_users desc, city, ci.city_id
