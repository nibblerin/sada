with source as (

    select * from {{ source('pagila', 'film') }}

),

renamed as (

    select
        cast(film_id as integer)                                  as film_id,
        trim(title)                                               as title,
        description,
        cast(release_year as integer)                             as release_year,
        cast(language_id as integer)                              as language_id,
        cast(original_language_id as integer)                     as original_language_id,
        cast(rental_duration as integer)                          as rental_duration_days,
        cast(rental_rate as decimal(10, 2))                       as rental_rate,
        cast(length as integer)                                   as length_minutes,
        cast(replacement_cost as decimal(10, 2))                  as replacement_cost,
        upper(trim(rating))                                       as rating,
        cast(last_update as {{ dbt.type_timestamp() }})           as updated_at,
        special_features,
        fulltext,
        cast(length_hours as integer)                               as length_hours,
        cast(_airbyte_extracted_at as {{ dbt.type_timestamp() }}) as _airbyte_extracted_at
    from source

)

select * from renamed
