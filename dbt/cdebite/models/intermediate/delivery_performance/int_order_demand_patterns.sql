SELECT
    r.city,
    r.cuisine_type,

    DATE_TRUNC('hour', o.placed_at) AS order_hour,

    COUNT(o.order_id) AS total_orders,

    COUNT(
        CASE
            WHEN LOWER(TRIM(o.order_status)) = 'delivered'
            THEN 1
        END
    ) AS delivered_orders,

    COUNT(
        CASE
            WHEN LOWER(TRIM(o.order_status)) = 'cancelled'
            THEN 1
        END
    ) AS cancelled_orders

FROM {{ ref('stg_orders') }} o

LEFT JOIN {{ ref('stg_restaurants') }} r
    ON o.restaurant_id = r.restaurant_id

GROUP BY
    r.city,
    r.cuisine_type,
    DATE_TRUNC('hour', o.placed_at)