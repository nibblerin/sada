with returned_rentals as (

    select
        c.city_id,
        c.city_name as city,
        f.film_id,
        r.rental_hours
    from {{ ref('fact_rental') }} as r
    inner join {{ ref('dim_customer') }} as c on c.customer_key = r.customer_key
    inner join {{ ref('dim_film') }} as f on f.film_key = r.film_key
    where r.is_returned

),

city_groups as (

    select city_id, city, film_id, rental_hours,
           'starts_with_{{ var("city_name_prefix") }}' as city_group
    from returned_rentals
    where lower(city) like '{{ var("city_name_prefix") | lower }}%'

    union all

    select city_id, city, film_id, rental_hours,
           'contains_{{ var("city_name_contains") }}' as city_group
    from returned_rentals
    where city like '%{{ var("city_name_contains") | lower }}%'

),

category_hours as (

    select
        g.city_id,
        g.city,
        g.city_group,
        c.category_name as category,
        sum(g.rental_hours) as total_hours
    from city_groups as g
    inner join {{ ref('stg_film_category') }} as fc on fc.film_id = g.film_id
    inner join {{ ref('stg_category') }} as c on c.category_id = fc.category_id
    group by g.city_id, g.city, g.city_group, c.category_name

),

ranked as (

    select
        *,
        rank() over (partition by city_id, city_group order by total_hours desc) as rnk
    from category_hours

)

select
    city_id,
    city,
    city_group,
    category,
    round(total_hours, 2) as total_hours
from ranked
where rnk = 1
order by
    case when city_group like 'starts_with%' then 1 else 2 end,
    city,
    city_id,
    category
