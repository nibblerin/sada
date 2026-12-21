with source as (

    select * from {{ source('pagila', 'payment') }}

),

renamed as (

    select
        cast(payment_id as integer)                               as payment_id,
        cast(customer_id as integer)                              as customer_id,
        cast(staff_id as integer)                                 as staff_id,
        cast(rental_id as integer)                                as rental_id,
        cast(amount as decimal(10, 2))                            as amount,
        cast(payment_date as {{ dbt.type_timestamp() }})          as paid_at,
        uuid,
        cast(_airbyte_extracted_at as {{ dbt.type_timestamp() }}) as _airbyte_extracted_at
    from source

)

select * from renamed
