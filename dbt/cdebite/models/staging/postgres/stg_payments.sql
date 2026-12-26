SELECT DISTINCT
    TRIM(payment_id) AS payment_id,
    TRIM(order_id) AS order_id,
    LOWER(TRIM(payment_method)) AS payment_method,
    LOWER(TRIM(payment_status)) AS payment_status,
    CAST(amount AS NUMBER(12,2)) AS amount,
    UPPER(TRIM(currency)) AS currency,
    TRIM(provider_txn_ref) AS provider_txn_ref,
    CAST(attempt_number AS INTEGER) AS attempt_number,
    CAST(created_at AS TIMESTAMP_NTZ) AS created_at,
    CAST(updated_at AS TIMESTAMP_NTZ) AS updated_at

FROM {{ source('postgres', 'payments') }}