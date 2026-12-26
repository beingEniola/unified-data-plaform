{{ config(materialized='view') }}

SELECT DISTINCT
    TRIM(ticket_id) AS ticket_id,
    TRIM(order_id) AS order_id,
    TRIM(reason) AS reason,

    CAST(refund_amount AS NUMBER(12,2)) AS refund_amount,

    LOWER(TRIM(status)) AS status,

    CAST(created_at AS TIMESTAMP_NTZ) AS created_at,
    CAST(load_time AS TIMESTAMP_NTZ) AS load_time

FROM {{ source('spreadsheets', 'support_refunds_disputes') }}