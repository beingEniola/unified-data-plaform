WITH refunds AS (

    SELECT
        ticket_id,
        order_id,
        refund_amount,
        status,
        created_at
    FROM {{ ref('stg_support_refunds_disputes') }}

),

refund_summary AS (

    SELECT
        order_id,
        COUNT(ticket_id) AS refund_ticket_count,
        SUM(COALESCE(refund_amount, 0)) AS total_refund_amount,
        MAX(created_at) AS latest_refund_at

    FROM refunds
    GROUP BY order_id

)

SELECT *
FROM refund_summary