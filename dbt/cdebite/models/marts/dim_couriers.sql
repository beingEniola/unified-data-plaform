{{ config(materialized='table') }}

SELECT
    {{ dbt_utils.generate_surrogate_key(['courier_id']) }}
        AS courier_key,

    courier_id,
    full_name,
    phone_number,
    city,
    vehicle_type,
    created_at

FROM {{ ref('stg_couriers') }}

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY courier_id
    ORDER BY created_at DESC NULLS LAST
) = 1