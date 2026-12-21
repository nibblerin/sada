with source as (

    select * from {{ source('pagila', 'inventory') }}

),

renamed as (

    select
        cast(inventory_id as integer)                             as inventory_id,
        cast(film_id as integer)                                  as film_id,
        cast(store_id as integer)                                 as store_id,
        cast(last_update as {{ dbt.type_timestamp() }})           as updated_at,
        cast(_airbyte_extracted_at as {{ dbt.type_timestamp() }}) as _airbyte_extracted_at
    from source

)

select * from renamed
