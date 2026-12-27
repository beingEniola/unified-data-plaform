SELECT
    order_id,
    user_id,
    restaurant_id,
    courier_id,
    order_status,
    placed_at,
    preparing_at,
    picked_up_at,
    delivered_at,
    cancelled_at,

    DATEDIFF(
        'minute',
        placed_at,
        preparing_at
    ) AS order_to_preparing_mins,

    DATEDIFF(
        'minute',
        preparing_at,
        picked_up_at
    ) AS preparation_duration_mins,

    DATEDIFF(
        'minute',
        picked_up_at,
        delivered_at
    ) AS courier_transit_mins,

    DATEDIFF(
        'minute',
        placed_at,
        delivered_at
    ) AS total_delivery_mins,

    CASE
        WHEN LOWER(TRIM(order_status)) = 'delivered'
             AND delivered_at IS NOT NULL
        THEN 1
        ELSE 0
    END AS is_delivered,

    CASE
        WHEN LOWER(TRIM(order_status)) = 'cancelled'
             OR cancelled_at IS NOT NULL
        THEN 1
        ELSE 0
    END AS is_cancelled

FROM {{ ref('stg_orders') }}