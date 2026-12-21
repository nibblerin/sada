with film_actors as (

    select * from {{ ref('stg_film_actor') }}

),
films as (

    select * from {{ ref('stg_film') }}

),
actors as (

    select * from {{ ref('stg_actor') }}

),
joined as (
    select
        {{ dbt_utils.generate_surrogate_key(['film_actors.film_id', 'film_actors.actor_id']) }} as film_actor_key,
        {{ dbt_utils.generate_surrogate_key(['film_actors.film_id']) }} as film_key,
        {{ dbt_utils.generate_surrogate_key(['film_actors.actor_id']) }} as actor_key,
        film_actors.film_id,
        film_actors.actor_id
    from film_actors
    inner join films
        on film_actors.film_id = films.film_id
    inner join actors
        on film_actors.actor_id = actors.actor_id
)
select * from joined
