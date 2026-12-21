with source as (

    select * from {{ source('pagila', 'city') }}

),

renamed as (

    select
        cast(city_id as integer)                                  as city_id,
        trim(city)                                                as city_name,
        cast(country_id as integer)                               as country_id,
        cast(last_update as {{ dbt.type_timestamp() }})           as updated_at,
        cast(_airbyte_extracted_at as {{ dbt.type_timestamp() }}) as _airbyte_extracted_at
    from source

)

select * from renamed
