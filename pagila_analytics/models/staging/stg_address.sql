with source as (

    select * from {{ source('pagila', 'address') }}

),

renamed as (

    select
        cast(address_id as integer)                               as address_id,
        trim(address)                                             as address_line_1,
        nullif(trim(address2), '')                                as address_line_2,
        trim(district)                                            as district,
        cast(city_id as integer)                                  as city_id,
        nullif(trim(postal_code), '')                             as postal_code,
        trim(phone)                                               as phone,
        cast(last_update as {{ dbt.type_timestamp() }})           as updated_at,
        cast(_airbyte_extracted_at as {{ dbt.type_timestamp() }}) as _airbyte_extracted_at,
    from source

)

select * from renamed
