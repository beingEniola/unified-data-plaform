SELECT DISTINCT
    TRIM(restaurant_id) AS restaurant_id,
    TRIM(restaurant_name) AS restaurant_name,
    INITCAP(TRIM(cuisine_type)) AS cuisine_type,
    INITCAP(TRIM(city)) AS city,
    TRIM(street_address) AS street_address,
    CAST(latitude AS FLOAT) AS latitude,
    CAST(longitude AS FLOAT) AS longitude,
    CAST(avg_prep_time_mins AS INTEGER) AS avg_prep_time_mins,
    CAST(is_active AS BOOLEAN) AS is_active,
    CAST(created_at AS TIMESTAMP_NTZ) AS created_at,
    CAST(updated_at AS TIMESTAMP_NTZ) AS updated_at,
    CAST(load_time AS TIMESTAMP_NTZ) AS load_time

FROM {{ source('postgres', 'restaurants') }}