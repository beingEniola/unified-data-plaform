WITH orders AS (

    SELECT
        o.order_id,
        o.user_id,
        o.restaurant_id,
        o.promo_code,
        o.placed_at,
        o.discount_amount,
        o.subtotal_amount,
        r.city

    FROM {{ ref('stg_orders') }} o

    LEFT JOIN {{ ref('stg_restaurants') }} r
        ON o.restaurant_id = r.restaurant_id

),

promotions AS (

    SELECT
        campaign_promo_id,
        campaign_name,
        promo_code,
        discount_type,
        discount_value,
        min_order_subtotal,
        start_date,
        end_date,
        target_city
    FROM {{ ref('stg_marketing_campaigns_promos') }}

),

matched_promotions AS (

    SELECT
        o.order_id,
        o.user_id,
        o.restaurant_id,
        o.promo_code,
        o.placed_at,
        o.discount_amount,
        o.subtotal_amount,

        p.campaign_promo_id,
        p.campaign_name,
        p.discount_type,
        p.discount_value,

        ROW_NUMBER() OVER (
            PARTITION BY o.order_id
            ORDER BY p.start_date DESC
        ) AS promotion_rank

    FROM orders o

    LEFT JOIN promotions p
        ON LOWER(TRIM(o.promo_code)) =
           LOWER(TRIM(p.promo_code))

        AND TO_DATE(o.placed_at) >= p.start_date
        AND TO_DATE(o.placed_at) <= p.end_date

        AND (
            p.target_city IS NULL
            OR UPPER(TRIM(p.target_city)) = 'ALL'
            OR UPPER(TRIM(o.city)) = UPPER(TRIM(p.target_city))
        )

        AND o.subtotal_amount >= p.min_order_subtotal

)

SELECT
    order_id,
    user_id,
    restaurant_id,
    promo_code,
    placed_at,
    subtotal_amount,
    discount_amount,
    campaign_promo_id,
    campaign_name,
    discount_type,
    discount_value

FROM matched_promotions

WHERE promotion_rank = 1