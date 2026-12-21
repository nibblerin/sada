with source as (

    select * from {{ source('pagila', 'actor') }}

),

renamed as (

    select
        cast(actor_id as integer)                                 as actor_id,
        trim(first_name)                                          as first_name,
        trim(last_name)                                           as last_name,
        cast(last_update as {{ dbt.type_timestamp() }})           as updated_at,
        cast(_airbyte_extracted_at as {{ dbt.type_timestamp() }}) as _airbyte_extracted_at
    from source

)

select * from renamed
