SELECT
    session_id,
    user_id,

    COUNT(event_id) AS total_events,

    COUNT(DISTINCT event_name) AS distinct_event_types,

    MIN(event_timestamp) AS first_event_at,

    MAX(event_timestamp) AS last_event_at,

    COUNT(
        CASE
            WHEN order_id IS NOT NULL THEN 1
        END
    ) AS events_with_order_id

FROM {{ ref('stg_app_events') }}

GROUP BY
    session_id,
    user_id