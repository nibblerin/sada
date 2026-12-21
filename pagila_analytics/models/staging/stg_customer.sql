with source as (

    select * from {{ source('pagila', 'customer') }}

),

renamed as (

    select
        cast(customer_id as integer)                              as customer_id,
        cast(store_id as integer)                                 as store_id,
        trim(first_name)                                          as first_name,
        trim(last_name)                                           as last_name,
        lower(trim(email))                                        as email,
        cast(address_id as integer)                               as address_id,
        cast(activebool as boolean)                               as activebool,
        cast(create_date as date)                                 as created_date,
        cast(last_update as {{ dbt.type_timestamp() }})           as updated_at,
        cast(active as integer)                                   as active,
        uuid,
        cast(_airbyte_extracted_at as {{ dbt.type_timestamp() }}) as _airbyte_extracted_at
    from source

)

select * from renamed
