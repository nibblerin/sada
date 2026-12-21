with source as (

    select * from {{ source('pagila', 'category') }}

),

renamed as (

    select
        cast(category_id as integer)                              as category_id,
        trim(name)                                                as category_name,
        cast(last_update as {{ dbt.type_timestamp() }})           as updated_at,
        cast(_airbyte_extracted_at as {{ dbt.type_timestamp() }}) as _airbyte_extracted_at
    from source

)

select * from renamed
