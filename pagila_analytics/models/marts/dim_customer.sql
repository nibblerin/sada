select
    {{ dbt_utils.generate_surrogate_key(['customer_id']) }} as customer_key,
    customer_id,
    store_id,
    first_name,
    last_name,
    full_name,
    email,
    is_active,
    created_date,
    address_line_1,
    address_line_2,
    district,
    postal_code,
    phone,
    city_id,
    city_name
from {{ ref('int_customer_enriched') }}
