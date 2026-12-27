WITH orders AS (

    SELECT
        order_id,
        courier_id,
        placed_at,
        delivered_at,
        order_status
    FROM {{ ref('stg_orders') }}

),

shifts AS (

    SELECT
        shift_id,
        courier_id,
        shift_start_ts,
        shift_end_ts,
        base_hourly_rate,
        peak_bonus_per_order
    FROM {{ ref('stg_courier_shifts_incentives') }}

),

shift_orders AS (

    SELECT
        s.shift_id,
        s.courier_id,
        s.shift_start_ts,
        s.shift_end_ts,
        s.base_hourly_rate,
        s.peak_bonus_per_order,

        o.order_id

    FROM shifts s

    INNER JOIN orders o
        ON s.courier_id = o.courier_id
        AND o.delivered_at >= s.shift_start_ts
        AND o.delivered_at < s.shift_end_ts
        AND LOWER(TRIM(o.order_status)) = 'delivered'

),

shift_costs AS (

    SELECT
        shift_id,
        courier_id,
        shift_start_ts,
        shift_end_ts,
        base_hourly_rate,
        peak_bonus_per_order,

        DATEDIFF(
            'second',
            shift_start_ts,
            shift_end_ts
        ) / 3600.0 AS shift_hours,

        COUNT(DISTINCT order_id) AS completed_orders

    FROM shift_orders

    GROUP BY
        shift_id,
        courier_id,
        shift_start_ts,
        shift_end_ts,
        base_hourly_rate,
        peak_bonus_per_order

),

allocated_costs AS (

    SELECT
        so.order_id,
        so.shift_id,
        so.courier_id,

        sc.shift_hours * sc.base_hourly_rate
            / NULLIF(sc.completed_orders, 0)
            AS allocated_base_cost,

        COALESCE(sc.peak_bonus_per_order, 0)
            AS peak_bonus_cost

    FROM shift_orders so

    INNER JOIN shift_costs sc
        ON so.shift_id = sc.shift_id

),

order_costs AS (

    SELECT
        order_id,
        SUM(allocated_base_cost) AS allocated_base_cost,
        SUM(peak_bonus_cost) AS peak_bonus_cost,
        SUM(allocated_base_cost + peak_bonus_cost)
            AS estimated_courier_cost

    FROM allocated_costs
    GROUP BY order_id

)

SELECT *
FROM order_costs