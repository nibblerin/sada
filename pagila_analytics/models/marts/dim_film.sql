with films as (

    select * from {{ ref('stg_film') }}

),

film_categories as (

    select * from {{ ref('stg_film_category') }}

),

categories as (

    select * from {{ ref('stg_category') }}

),

film_categories_joined as (

    select
        cast(film_categories.film_id as integer) as film_id,
        categories.category_name

    from film_categories
    inner join categories
        on film_categories.category_id = categories.category_id

),

categories_aggregated as (

    select
        film_id,
        count(*) as category_count,
        {{ dbt.listagg('category_name', "', '", 'order by category_name') }} as category_names,
        min(category_name) as primary_category_name

    from film_categories_joined
    group by film_id

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['films.film_id']) }} as film_key,
        films.film_id,
        films.title,
        films.description,
        films.release_year,
        films.rating,
        films.rental_duration_days,
        films.rental_rate,
        films.length_minutes,
        films.replacement_cost,
        categories_aggregated.primary_category_name,
        categories_aggregated.category_names,
        coalesce(categories_aggregated.category_count, 0) as category_count

    from films
    left join categories_aggregated
        on films.film_id = categories_aggregated.film_id

)

select * from final
