SELECT DISTINCT
    TRIM(courier_id) AS courier_id,
    TRIM(full_name) AS full_name,
    TRIM(phone_number) AS phone_number,
    INITCAP(TRIM(city)) AS city,
    LOWER(TRIM(vehicle_type)) AS vehicle_type,
    CAST(created_at AS TIMESTAMP_NTZ) AS created_at,
    CAST(load_time AS TIMESTAMP_NTZ) AS load_time

FROM {{ source('postgres', 'couriers') }}