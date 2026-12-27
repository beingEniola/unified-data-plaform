WITH orders AS (

    SELECT
        order_id,
        subtotal_amount,
        delivery_fee,
        discount_amount,
        total_amount,
        placed_at,
        order_status

    FROM {{ ref('stg_orders') }}

),

order_revenue AS (

    SELECT
        order_id,

        subtotal_amount,
        delivery_fee,
        discount_amount,
        total_amount,

        -- Amount before discounts
        COALESCE(subtotal_amount, 0)
            + COALESCE(delivery_fee, 0)
            AS gross_order_value,

        -- Amount after discounts
        COALESCE(subtotal_amount, 0)
            + COALESCE(delivery_fee, 0)
            - COALESCE(discount_amount, 0)
            AS calculated_net_order_value,

        -- Compare calculated value with source total
        total_amount
            - (
                COALESCE(subtotal_amount, 0)
                + COALESCE(delivery_fee, 0)
                - COALESCE(discount_amount, 0)
            )
            AS order_value_difference,

        placed_at,
        order_status

    FROM orders

)

SELECT *
FROM order_revenue
