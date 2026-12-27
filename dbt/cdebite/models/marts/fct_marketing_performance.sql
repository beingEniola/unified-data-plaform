WITH orders AS (

    SELECT
        order_id,
        user_id,
        restaurant_id,
        placed_at,
        order_status,
        promo_code
    FROM {{ ref('stg_orders') }}

),

completed_order_history AS (

    SELECT
        order_id,
        user_id,

        ROW_NUMBER() OVER (
            PARTITION BY user_id
            ORDER BY placed_at, order_id
        ) AS delivered_order_number

    FROM orders

    WHERE LOWER(order_status) = 'delivered'

),

promo_attribution AS (

    SELECT
        order_id,
        campaign_promo_id,
        campaign_name,
        promo_code,
        discount_type,
        discount_value

    FROM {{ ref('int_order_promo_attribution') }}

    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY order_id
        ORDER BY campaign_promo_id
    ) = 1

)

SELECT
    {{ dbt_utils.generate_surrogate_key(['o.order_id']) }}
        AS order_key,

    cu.customer_key,
    re.restaurant_key,
    pr.promotion_key,
    dt.date_key,

    o.order_id,
    o.placed_at,
    o.order_status,
    o.promo_code,

    p.campaign_promo_id,
    p.campaign_name,
    p.discount_type,
    p.discount_value,

    h.delivered_order_number,

    CASE
        WHEN h.delivered_order_number > 1 THEN TRUE
        ELSE FALSE
    END AS is_repeat_delivered_order,

    CASE
        WHEN p.campaign_promo_id IS NOT NULL THEN TRUE
        ELSE FALSE
    END AS used_promotion

FROM orders o

LEFT JOIN promo_attribution p
    ON o.order_id = p.order_id

LEFT JOIN completed_order_history h
    ON o.order_id = h.order_id

LEFT JOIN {{ ref('dim_customers') }} cu
    ON o.user_id = cu.user_id

LEFT JOIN {{ ref('dim_restaurants') }} re
    ON o.restaurant_id = re.restaurant_id

LEFT JOIN {{ ref('dim_promotions') }} pr
    ON p.campaign_promo_id = pr.campaign_promo_id

LEFT JOIN {{ ref('dim_date') }} dt
    ON TO_DATE(o.placed_at) = dt.full_date