with category_sales as (

    select
        c.category_name as category,
        sum(r.amount)   as total_sales
    from {{ ref('fact_revenue') }} as r
    inner join {{ ref('dim_film') }} as f on f.film_key = r.film_key
    inner join {{ ref('stg_film_category') }} as fc on fc.film_id = f.film_id
    inner join {{ ref('stg_category') }} as c on c.category_id = fc.category_id
    group by c.category_name

),

ranked as (

    select
        category,
        total_sales,
        rank() over (order by total_sales desc) as rnk
    from category_sales

)

select category, total_sales
from ranked
where rnk = 1
