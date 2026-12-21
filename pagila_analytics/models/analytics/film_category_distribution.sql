select
    c.category_name as category,
    count(*)        as movie_count
from {{ ref('stg_film_category') }} as fc
inner join {{ ref('stg_category') }} as c on c.category_id = fc.category_id
group by c.category_name
order by movie_count desc, category
