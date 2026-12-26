SELECT DISTINCT
    TRIM(order_item_id) AS order_item_id,
    TRIM(order_id) AS order_id,
    TRIM(item_name) AS item_name,
    INITCAP(TRIM(item_category)) AS item_category,
    CAST(quantity AS INTEGER) AS quantity,
    CAST(unit_price AS NUMBER(12,2)) AS unit_price,
    CAST(line_total AS NUMBER(12,2)) AS line_total,
    CAST(created_at AS TIMESTAMP_NTZ) AS created_at,
    CAST(load_time AS TIMESTAMP_NTZ) AS load_time

FROM {{ source('postgres', 'order_items') }}