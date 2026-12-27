WITH shifts AS (

    SELECT
        shift_id,
        courier_id,
        city,
        vehicle_type,
        shift_start_ts,
        shift_end_ts,
        base_hourly_rate,
        peak_bonus_per_order,

        DATEDIFF(
            'minute',
            shift_start_ts,
            shift_end_ts
        ) / 60.0 AS scheduled_shift_hours

    FROM {{ ref('stg_courier_shifts_incentives') }}

),

orders AS (

    SELECT
        order_id,
        courier_id,
        placed_at,
        delivered_at,
        order_status

    FROM {{ ref('stg_orders') }}

),

shift_activity AS (

    SELECT
        s.shift_id,
        s.courier_id,
        s.city,
        s.vehicle_type,
        s.shift_start_ts,
        s.shift_end_ts,
        s.scheduled_shift_hours,

        COUNT(DISTINCT o.order_id) AS completed_orders

    FROM shifts s

    LEFT JOIN orders o
        ON s.courier_id = o.courier_id
        AND o.delivered_at >= s.shift_start_ts
        AND o.delivered_at < s.shift_end_ts
        AND LOWER(TRIM(o.order_status)) = 'delivered'

    GROUP BY
        s.shift_id,
        s.courier_id,
        s.city,
        s.vehicle_type,
        s.shift_start_ts,
        s.shift_end_ts,
        s.scheduled_shift_hours

)

SELECT *
FROM shift_activity