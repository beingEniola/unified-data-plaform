SELECT DISTINCT
    TRIM(order_id) AS order_id,
    TRIM(user_id) AS user_id,
    TRIM(restaurant_id) AS restaurant_id,
    TRIM(courier_id) AS courier_id,
    UPPER(TRIM(promo_code)) AS promo_code,
    LOWER(TRIM(order_status)) AS order_status,

    CAST(subtotal_amount AS NUMBER(12,2)) AS subtotal_amount,
    CAST(delivery_fee AS NUMBER(12,2)) AS delivery_fee,
    CAST(discount_amount AS NUMBER(12,2)) AS discount_amount,
    CAST(total_amount AS NUMBER(12,2)) AS total_amount,

    CAST(placed_at AS TIMESTAMP_NTZ) AS placed_at,
    CAST(preparing_at AS TIMESTAMP_NTZ) AS preparing_at,
    CAST(picked_up_at AS TIMESTAMP_NTZ) AS picked_up_at,
    CAST(delivered_at AS TIMESTAMP_NTZ) AS delivered_at,
    CAST(cancelled_at AS TIMESTAMP_NTZ) AS cancelled_at,
    CAST(updated_at AS TIMESTAMP_NTZ) AS updated_at,
    CAST(load_time AS TIMESTAMP_NTZ) AS load_time

FROM {{ source('postgres', 'orders') }}