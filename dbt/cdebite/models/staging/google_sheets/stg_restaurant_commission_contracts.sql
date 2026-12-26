SELECT DISTINCT
    TRIM(contract_id) AS contract_id,
    TRIM(restaurant_id) AS restaurant_id,
    TRIM(restaurant_name) AS restaurant_name,

    CAST(commission_pct AS NUMBER(5,2)) AS commission_pct,
    CAST(onboarding_fee AS NUMBER(12,2)) AS onboarding_fee,

    CAST(effective_from AS DATE) AS effective_from,
    CAST(effective_to AS DATE) AS effective_to,

    CAST(load_time AS TIMESTAMP_NTZ) AS load_time

FROM {{ source('spreadsheets', 'restaurant_commission_contracts') }}