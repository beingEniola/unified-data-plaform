WITH payment_attempts AS (

    SELECT
        payment_id,
        order_id,
        payment_method,
        LOWER(TRIM(payment_status)) AS payment_status,
        amount,
        currency,
        attempt_number,
        provider_txn_ref,
        created_at

    FROM {{ ref('stg_payments') }}

),

order_payment_summary AS (

    SELECT
        order_id,

        COUNT(payment_id) AS total_payment_attempts,

        SUM(
            CASE
                WHEN payment_status = 'successful' THEN 1
                ELSE 0
            END
        ) AS successful_payment_attempts,

        SUM(
            CASE
                WHEN payment_status = 'failed' THEN 1
                ELSE 0
            END
        ) AS failed_payment_attempts,

        SUM(
            CASE
                WHEN payment_status = 'successful' THEN amount
                ELSE 0
            END
        ) AS successful_payment_amount,

        SUM(
            CASE
                WHEN payment_status = 'failed' THEN amount
                ELSE 0
            END
        ) AS failed_attempt_amount,

        MAX(
            CASE
                WHEN payment_status = 'successful' THEN created_at
            END
        ) AS last_successful_payment_at,

        MAX(created_at) AS last_payment_attempt_at,

        COUNT(DISTINCT currency) AS currency_count,

        MAX(currency) AS payment_currency

    FROM payment_attempts

    GROUP BY order_id

)

SELECT *
FROM order_payment_summary