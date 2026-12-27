SELECT
    TRIM(ping_id) AS ping_id,
    TRIM(courier_id) AS courier_id,
    TRIM(order_id) AS order_id,

    CAST(ping_timestamp AS TIMESTAMP_NTZ) AS ping_timestamp,
    CAST(received_at AS TIMESTAMP_NTZ) AS received_at,

    CAST(latitude AS FLOAT) AS latitude,
    CAST(longitude AS FLOAT) AS longitude,
    CAST(speed_kmh AS FLOAT) AS speed_kmh,
    CAST(heading_deg AS FLOAT) AS heading_deg,
    CAST(accuracy_m AS FLOAT) AS accuracy_m,

    LOWER(TRIM(courier_status)) AS courier_status,
    CAST(battery_pct AS FLOAT) AS battery_pct

FROM {{ source('events_stream', 'driver_gps_pings') }}
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY TRIM(ping_id)
    ORDER BY CAST(received_at AS TIMESTAMP_NTZ) DESC, CAST(ping_timestamp AS TIMESTAMP_NTZ) DESC
) = 1
