with payments as (

    select * from {{ ref('stg_payment') }}

),

rental_facts as (

    select rental_id, film_id, store_id from {{ ref('int_rental_facts') }}

),

final as (

    select
        -- keys
        payments.payment_id,
        payments.rental_id,
        {{ dbt_utils.generate_surrogate_key(['payments.customer_id']) }} as customer_key,
        {{ dbt_utils.generate_surrogate_key(['rental_facts.film_id']) }} as film_key,
        {{ date_key('cast(payments.paid_at as date)') }} as payment_date_key,

        rental_facts.store_id,
        payments.staff_id,
        payments.paid_at,
        payments.amount

    from payments
    left join rental_facts
        on payments.rental_id = rental_facts.rental_id

)

select * from final