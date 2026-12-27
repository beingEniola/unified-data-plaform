WITH orders AS (

    SELECT
        order_id,
        user_id,
        restaurant_id,
        courier_id,
        placed_at,
        order_status
    FROM {{ ref('stg_orders') }}

),

delivery_metrics AS (

    SELECT *
    FROM {{ ref('int_order_delivery_metrics') }}

),

gps_by_order AS (

    SELECT
        order_id,
        COUNT(*) AS gps_ping_count,
        AVG(speed_kmh) AS avg_courier_speed_kmh,
        MAX(speed_kmh) AS max_courier_speed_kmh,
        AVG(accuracy_m) AS avg_gps_accuracy_m,
        AVG(battery_pct) AS avg_courier_battery_pct

    FROM {{ ref('stg_driver_gps_pings') }}

    WHERE order_id IS NOT NULL

    GROUP BY order_id

)

SELECT
    {{ dbt_utils.generate_surrogate_key(['o.order_id']) }}
        AS order_key,

    cu.customer_key,
    re.restaurant_key,
    co.courier_key,
    dt.date_key,

    o.order_id,
    o.placed_at,
    o.order_status,

    d.preparation_duration_mins,
    d.courier_transit_mins,
    d.total_delivery_mins,

    CASE
        WHEN o.order_status = 'delivered' THEN TRUE
        ELSE FALSE
    END AS is_delivered,

    CASE
        WHEN o.order_status = 'cancelled' THEN TRUE
        ELSE FALSE
    END AS is_cancelled,

    COALESCE(g.gps_ping_count, 0) AS gps_ping_count,
    g.avg_courier_speed_kmh,
    g.max_courier_speed_kmh,
    g.avg_gps_accuracy_m,
    g.avg_courier_battery_pct

FROM orders o

LEFT JOIN delivery_metrics d
    ON o.order_id = d.order_id

LEFT JOIN gps_by_order g
    ON o.order_id = g.order_id

LEFT JOIN {{ ref('dim_customers') }} cu
    ON o.user_id = cu.user_id

LEFT JOIN {{ ref('dim_restaurants') }} re
    ON o.restaurant_id = re.restaurant_id

LEFT JOIN {{ ref('dim_couriers') }} co
    ON o.courier_id = co.courier_id

LEFT JOIN {{ ref('dim_date') }} dt
    ON TO_DATE(o.placed_at) = dt.full_date