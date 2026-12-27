SELECT
    campaign_promo_id,
    campaign_name,
    promo_code,

    COUNT(order_id) AS total_orders_using_promo,

    COUNT(DISTINCT user_id) AS unique_customers_using_promo,

    SUM(COALESCE(discount_amount, 0))
        AS total_discount_amount,

    SUM(COALESCE(subtotal_amount, 0))
        AS total_order_subtotal,

    AVG(discount_amount) AS average_discount_amount

FROM {{ ref('int_order_promo_attribution') }}

GROUP BY
    campaign_promo_id,
    campaign_name,
    promo_code