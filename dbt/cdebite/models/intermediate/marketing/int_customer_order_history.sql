WITH customer_orders AS (

    SELECT
        order_id,
        user_id,
        placed_at,
        order_status,
        total_amount

    FROM {{ ref('stg_orders') }}

),

order_history AS (

    SELECT
        order_id,
        user_id,
        placed_at,
        order_status,
        total_amount,

        ROW_NUMBER() OVER (
            PARTITION BY user_id
            ORDER BY placed_at
        ) AS customer_order_number,

        LAG(placed_at) OVER (
            PARTITION BY user_id
            ORDER BY placed_at
        ) AS previous_order_at,

        COUNT(*) OVER (
            PARTITION BY user_id
            ORDER BY placed_at
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_order_count

    FROM customer_orders

)

SELECT
    *,

    DATEDIFF(
        'day',
        previous_order_at,
        placed_at
    ) AS days_since_previous_order,

    CASE
        WHEN customer_order_number > 1 THEN 1
        ELSE 0
    END AS is_repeat_order

FROM order_history