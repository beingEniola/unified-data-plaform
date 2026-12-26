{{ config(materialized='view') }}

SELECT DISTINCT
    TRIM(campaign_promo_id) AS campaign_promo_id,
    TRIM(campaign_name) AS campaign_name,
    UPPER(TRIM(promo_code)) AS promo_code,
    LOWER(TRIM(discount_type)) AS discount_type,

    CAST(discount_value AS NUMBER(12,2)) AS discount_value,
    CAST(min_order_subtotal AS NUMBER(12,2)) AS min_order_subtotal,

    CAST(start_date AS DATE) AS start_date,
    CAST(end_date AS DATE) AS end_date,

    INITCAP(TRIM(target_city)) AS target_city,

    CAST(load_time AS TIMESTAMP_NTZ) AS load_time

FROM {{ source('spreadsheets', 'marketing_campaigns_promos') }}