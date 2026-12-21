select
    a.actor_id,
    a.first_name,
    a.last_name,
    count(*) as rental_num
from {{ ref('fact_rental') }} as r
inner join {{ ref('int_film_actor_bridge') }} as b on b.film_key = r.film_key
inner join {{ ref('dim_actor') }} as a on a.actor_key = b.actor_key
group by a.actor_id, a.first_name, a.last_name
order by rental_num desc, a.actor_id
limit {{ var('top_actors_limit') }}

