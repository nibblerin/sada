with all_dates as (

    select cast(rented_at as date) as d from {{ ref('int_rental_facts') }}
    union all
    select cast(returned_at as date) as d from {{ ref('int_rental_facts') }}
    union all
    select cast(paid_at as date) as d from {{ ref('stg_payment') }}

),

bounds as (

    select
        {{ dbt.date_trunc('year', 'min(d)') }}                                   as start_date,
        {{ dbt.dateadd('year', 1, dbt.date_trunc('year', 'max(d)')) }}           as end_date
    from all_dates

),

numbers as (

    {{ dbt_utils.generate_series(var('dim_date_max_days')) }}

),

spine as (

    select
        cast({{ dbt.dateadd('day', 'numbers.generated_number - 1', 'bounds.start_date') }} as date) as date_day
    from numbers
    cross join bounds

),

days as (

    select
        date_day,
        {{ iso_day_of_week('date_day') }} as day_of_week_iso
    from spine
    where date_day < (select end_date from bounds)

),

parts as (

    select
        date_day,
        day_of_week_iso,
        cast(extract(year from date_day) as integer)    as year_number,
        cast(extract(quarter from date_day) as integer) as quarter_number,
        cast(extract(month from date_day) as integer)   as month_number,
        cast(extract(day from date_day) as integer)     as day_of_month,
        cast({{ iso_week_of_year('date_day') }} as integer) as iso_week_number
    from days

),

final as (

    select
        {{ date_key('date_day') }} as date_key,
        date_day,
        year_number,
        quarter_number,
        month_number,
        case month_number
            when 1 then 'January'   when 2 then 'February' when 3 then 'March'
            when 4 then 'April'     when 5 then 'May'      when 6 then 'June'
            when 7 then 'July'      when 8 then 'August'   when 9 then 'September'
            when 10 then 'October'  when 11 then 'November' when 12 then 'December'
        end as month_name,
        cast(year_number as varchar) || '-' || lpad(cast(month_number as varchar), 2, '0') as year_month,
        day_of_month,
        iso_week_number,
        day_of_week_iso,
        case day_of_week_iso
            when 1 then 'Monday'   when 2 then 'Tuesday'  when 3 then 'Wednesday'
            when 4 then 'Thursday' when 5 then 'Friday'   when 6 then 'Saturday'
            when 7 then 'Sunday'
        end as day_name,
        day_of_week_iso in (6, 7) as is_weekend
    from parts

)

select * from final