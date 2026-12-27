SELECT DISTINCT
    TRIM(ticket_id) AS ticket_id,
    TRIM(order_id) AS order_id,
    TRIM(reason) AS reason,

    CAST(refund_amount AS NUMBER(12,2)) AS refund_amount,

    LOWER(TRIM(status)) AS status,

    CAST(created_at AS TIMESTAMP_NTZ) AS created_at

FROM {{ source('google_sheets', 'support_refunds_disputes') }}