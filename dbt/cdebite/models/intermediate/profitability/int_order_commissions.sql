WITH orders AS (

    SELECT
        order_id,
        restaurant_id,
        subtotal_amount,
        placed_at

    FROM {{ ref('stg_orders') }}

),

commission_contracts AS (

    SELECT
        contract_id,
        restaurant_id,
        commission_pct,
        effective_from,
        effective_to

    FROM {{ ref('stg_restaurant_commission_contracts') }}

),

matched_commissions AS (

    SELECT
        o.order_id,
        o.restaurant_id,
        o.subtotal_amount,
        o.placed_at,

        c.contract_id,
        c.commission_pct,
        c.effective_from,
        c.effective_to,

        ROW_NUMBER() OVER (
            PARTITION BY o.order_id
            ORDER BY c.effective_from DESC
        ) AS contract_rank

    FROM orders o

    LEFT JOIN commission_contracts c
        ON o.restaurant_id = c.restaurant_id
        AND o.placed_at >= c.effective_from
        AND (
            o.placed_at < c.effective_to
            OR c.effective_to IS NULL
        )

),

order_commissions AS (

    SELECT
        order_id,
        restaurant_id,
        contract_id,
        subtotal_amount,
        commission_pct,

        subtotal_amount * commission_pct / 100
            AS restaurant_commission_amount,

        placed_at,
        effective_from,
        effective_to

    FROM matched_commissions

    WHERE contract_rank = 1

)

SELECT *
FROM order_commissions