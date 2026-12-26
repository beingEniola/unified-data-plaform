SELECT DISTINCT
    TRIM(event_id) AS event_id,
    TRIM(session_id) AS session_id,
    TRIM(user_id) AS user_id,
    TRIM(order_id) AS order_id,
    TRIM(restaurant_id) AS restaurant_id,
    LOWER(TRIM(event_name)) AS event_name,

    CAST(event_timestamp AS TIMESTAMP_NTZ) AS event_timestamp,
    CAST(ingested_at AS TIMESTAMP_NTZ) AS ingested_at,

    UPPER(TRIM(promo_code)) AS promo_code,
    LOWER(TRIM(device_platform)) AS device_platform,
    TRIM(app_version) AS app_version,
    INITCAP(TRIM(city)) AS city,

    event_properties,

    CAST(load_time AS TIMESTAMP_NTZ) AS load_time

FROM {{ source('events', 'app_events') }}