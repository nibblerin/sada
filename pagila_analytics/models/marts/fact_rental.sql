with rental_facts as (

    select * from {{ ref('int_rental_facts') }}

),

final as (

    select
        rental_facts.rental_id,
        {{ dbt_utils.generate_surrogate_key(['rental_facts.customer_id']) }} as customer_key,
        {{ dbt_utils.generate_surrogate_key(['rental_facts.film_id']) }} as film_key,
        {{ date_key('cast(rental_facts.rented_at as date)') }} as rental_date_key,
        case
            when rental_facts.returned_at is not null
                then {{ date_key('cast(rental_facts.returned_at as date)') }}
        end as return_date_key,

        rental_facts.inventory_id,
        rental_facts.store_id,
        rental_facts.staff_id,
        rental_facts.rented_at,
        rental_facts.returned_at,
        rental_facts.is_returned,
        rental_facts.is_late,
        rental_facts.rental_hours,
        rental_facts.allowed_rental_days,
        rental_facts.payment_count,
        rental_facts.amount_paid

    from rental_facts

)

select * from final