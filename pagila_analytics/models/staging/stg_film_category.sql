with source as (

    select * from {{ source('pagila', 'film_category') }}

),

renamed as (

    select
        cast(film_id as integer)                                  as film_id,
        cast(category_id as integer)                              as category_id,
        cast(last_update as {{ dbt.type_timestamp() }})           as updated_at,
        cast(_airbyte_extracted_at as {{ dbt.type_timestamp() }}) as _airbyte_extracted_at
    from source

)

select * from renamed