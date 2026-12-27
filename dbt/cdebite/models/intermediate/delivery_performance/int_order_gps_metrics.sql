WITH gps_summary AS (

    SELECT
        order_id,
        courier_id,

        COUNT(ping_id) AS gps_ping_count,

        MIN(ping_timestamp) AS first_gps_ping_at,

        MAX(ping_timestamp) AS last_gps_ping_at,

        AVG(speed_kmh) AS average_speed_kmh,

        MAX(speed_kmh) AS maximum_speed_kmh,

        AVG(accuracy_m) AS average_gps_accuracy_m,

        AVG(battery_pct) AS average_battery_pct

    FROM {{ ref('stg_driver_gps_pings') }}

    WHERE order_id IS NOT NULL

    GROUP BY
        order_id,
        courier_id

)

SELECT *
FROM gps_summary