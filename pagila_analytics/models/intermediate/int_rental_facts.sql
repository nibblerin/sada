with rentals as (
    select * from {{ ref('stg_rental') }}
),
inventory as (
    select * from {{ ref('stg_inventory') }}
),
films as (
    select * from {{ ref('stg_film') }}
),
payments as (
    select * from {{ ref('stg_payment') }}
),
payments_aggregated as (
    select
        rental_id,
        count(*) as payment_count,
        sum(amount) as amount_paid
    from payments
    group by rental_id
),
joined as (
    select
        rentals.rental_id,
        rentals.customer_id,
        rentals.inventory_id,
        inventory.film_id,
        inventory.store_id,
        rentals.staff_id,
        rentals.rented_at,
        rentals.returned_at,
        films.rental_duration_days as allowed_rental_days,
        case
            when rentals.returned_at is not null
                then {{ dbt.datediff('rentals.rented_at', 'rentals.returned_at', 'second') }}
        end as rental_seconds,
        coalesce(payments_aggregated.payment_count, 0) as payment_count,
        coalesce(payments_aggregated.amount_paid, 0) as amount_paid
    from rentals
    left join inventory
        on rentals.inventory_id = inventory.inventory_id
    left join films
        on inventory.film_id = films.film_id
    left join payments_aggregated
        on rentals.rental_id = payments_aggregated.rental_id
),
final as (
    select
        rental_id,
        customer_id,
        inventory_id,
        film_id,
        store_id,
        staff_id,
        rented_at,
        returned_at,
        rental_seconds is not null as is_returned,
        cast(rental_seconds / 3600.0 as decimal(18, 6)) as rental_hours,
        allowed_rental_days,
        rental_seconds > allowed_rental_days * 86400 as is_late,
        payment_count,
        amount_paid
    from joined
)
select * from final
