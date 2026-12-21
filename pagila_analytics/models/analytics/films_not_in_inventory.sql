select
    f.film_id,
    f.title
from {{ ref('dim_film') }} as f
where not exists (
    select 1
    from {{ ref('stg_inventory') }} as i
    where i.film_id = f.film_id
)
order by f.title

