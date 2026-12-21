select
    {{ dbt_utils.generate_surrogate_key(['actor_id']) }} as actor_key,
    actor_id,
    first_name,
    last_name,
    first_name || ' ' || last_name as full_name
from {{ ref('stg_actor') }}