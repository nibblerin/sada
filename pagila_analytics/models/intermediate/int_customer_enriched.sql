with customers as (
    select * from {{ ref('stg_customer') }}
),
addresses as (
    select * from {{ ref('stg_address') }}
),
cities as (
    select * from {{ ref('stg_city') }}
),
joined as (
    select
        customers.customer_id,
        customers.store_id,
        customers.first_name,
        customers.last_name,
        customers.first_name || ' ' || customers.last_name as full_name,
        customers.email,
        customers.active = 1 as is_active,
        customers.created_date,
        addresses.address_id,
        addresses.address_line_1,
        addresses.address_line_2,
        addresses.district,
        addresses.postal_code,
        addresses.phone,
        cities.city_id,
        cities.city_name
    from customers
    left join addresses
        on customers.address_id = addresses.address_id
    left join cities
        on addresses.city_id = cities.city_id
)
select * from joined
