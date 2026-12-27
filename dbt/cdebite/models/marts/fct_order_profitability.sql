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

revenue AS (

    SELECT
        order_id,
        subtotal_amount,
        delivery_fee,
        discount_amount,
        total_amount,
        gross_order_value,
        calculated_net_order_value,
        order_value_difference
    FROM {{ ref('int_order_revenue') }}

),

payments AS (

    SELECT
        order_id,
        total_payment_attempts,
        successful_payment_attempts,
        failed_payment_attempts,
        successful_payment_amount,
        failed_attempt_amount,
        currency_count,
        payment_currency
    FROM {{ ref('int_order_payments') }}

),

commissions AS (

    SELECT
        order_id,
        contract_id,
        commission_pct,
        restaurant_commission_amount
    FROM {{ ref('int_order_commissions') }}

),

refunds AS (

    SELECT
        order_id,
        total_refund_amount
    FROM {{ ref('int_order_refunds') }}

),

courier_costs AS (

    SELECT
        order_id,
        estimated_courier_cost
    FROM {{ ref('int_order_courier_costs') }}

),

order_metrics AS (

    SELECT
        o.order_id,
        o.user_id,
        o.restaurant_id,
        o.courier_id,
        o.placed_at,
        o.order_status,

        r.subtotal_amount,
        r.delivery_fee,
        r.discount_amount,
        r.total_amount,
        r.gross_order_value,
        r.calculated_net_order_value,
        r.order_value_difference,

        p.total_payment_attempts,
        p.successful_payment_attempts,
        p.failed_payment_attempts,
        p.successful_payment_amount,
        p.failed_attempt_amount,
        p.currency_count,
        p.payment_currency,

        c.contract_id,
        c.commission_pct,
        c.restaurant_commission_amount AS commission_amount,

        COALESCE(rf.total_refund_amount, 0) AS refund_amount,
        COALESCE(cc.estimated_courier_cost, 0)
            AS estimated_courier_cost

    FROM orders o

    LEFT JOIN revenue r
        ON o.order_id = r.order_id

    LEFT JOIN payments p
        ON o.order_id = p.order_id

    LEFT JOIN commissions c
        ON o.order_id = c.order_id

    LEFT JOIN refunds rf
        ON o.order_id = rf.order_id

    LEFT JOIN courier_costs cc
        ON o.order_id = cc.order_id

)

SELECT
    {{ dbt_utils.generate_surrogate_key(['m.order_id']) }}
        AS order_key,

    cu.customer_key,
    re.restaurant_key,
    co.courier_key,
    dt.date_key,

    m.order_id,
    m.placed_at,
    m.order_status,

    m.subtotal_amount,
    m.delivery_fee,
    m.discount_amount,
    m.total_amount,
    m.gross_order_value,
    m.calculated_net_order_value,
    m.order_value_difference,

    m.total_payment_attempts,
    m.successful_payment_attempts,
    m.failed_payment_attempts,
    m.successful_payment_amount,
    m.failed_attempt_amount,
    m.currency_count,
    m.payment_currency,

    m.contract_id,
    m.commission_pct,
    m.commission_amount,

    m.refund_amount,
    m.estimated_courier_cost,

    COALESCE(m.commission_amount, 0)
        + COALESCE(m.delivery_fee, 0)
        - COALESCE(m.discount_amount, 0)
        - m.estimated_courier_cost
        - m.refund_amount
        AS estimated_platform_contribution,

    CASE
        WHEN m.contract_id IS NULL THEN TRUE
        ELSE FALSE
    END AS missing_commission_contract

FROM order_metrics m

LEFT JOIN {{ ref('dim_customers') }} cu
    ON m.user_id = cu.user_id

LEFT JOIN {{ ref('dim_restaurants') }} re
    ON m.restaurant_id = re.restaurant_id

LEFT JOIN {{ ref('dim_couriers') }} co
    ON m.courier_id = co.courier_id

LEFT JOIN {{ ref('dim_date') }} dt
    ON TO_DATE(m.placed_at) = dt.full_date