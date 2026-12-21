with data_dates as (

    select min(d) as min_d, max(d) as max_d
    from (
        select cast(rented_at as date) as d from {{ ref('int_rental_facts') }}
        union all
        select cast(returned_at as date) from {{ ref('int_rental_facts') }}
        union all
        select cast(paid_at as date) from {{ ref('stg_payment') }}
    ) as all_dates

),

calendar as (

    select min(date_day) as min_day, max(date_day) as max_day from {{ ref('dim_date') }}

)

select *
from data_dates
cross join calendar
where data_dates.min_d < calendar.min_day
   or data_dates.max_d > calendar.max_day