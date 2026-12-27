SELECT
    {{ dbt_utils.generate_surrogate_key(['restaurant_id']) }}
        AS restaurant_key,

    restaurant_id,
    restaurant_name,
    cuisine_type,
    city,
    street_address,
    latitude,
    longitude,
    avg_prep_time_mins,
    is_active,
    created_at,
    updated_at

FROM {{ ref('stg_restaurants') }}

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY restaurant_id
    ORDER BY updated_at DESC NULLS LAST
) = 1