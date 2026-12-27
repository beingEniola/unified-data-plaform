SELECT
    {{ dbt_utils.generate_surrogate_key(['campaign_promo_id']) }}
        AS promotion_key,

    campaign_promo_id,
    campaign_name,
    promo_code,
    discount_type,
    discount_value,
    min_order_subtotal,
    start_date,
    end_date,
    target_city

FROM {{ ref('stg_marketing_campaigns_promos') }}

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY campaign_promo_id
    ORDER BY start_date DESC NULLS LAST
) = 1