with children_films as (

    select distinct fc.film_id
    from {{ ref('stg_film_category') }} as fc
    inner join {{ ref('stg_category') }} as c on c.category_id = fc.category_id
    where c.category_name = '{{ var("children_category_name") }}'

),

actor_children as (

    select
        a.actor_id,
        a.first_name,
        a.last_name,
        count(*)                              as sum_of_appearance,
        rank() over (order by count(*) desc)  as rnk
    from {{ ref('int_film_actor_bridge') }} as b
    inner join children_films as cf on cf.film_id = b.film_id
    inner join {{ ref('dim_actor') }} as a on a.actor_id = b.actor_id
    group by a.actor_id, a.first_name, a.last_name

)

select actor_id, first_name, last_name, sum_of_appearance, rnk
from actor_children
where rnk <= {{ var('top_children_actors_limit') }}
order by rnk, actor_id
