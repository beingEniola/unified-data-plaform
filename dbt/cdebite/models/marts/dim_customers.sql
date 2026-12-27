SELECT
    {{ dbt_utils.generate_surrogate_key(['user_id']) }}
        AS customer_key,

    user_id,
    full_name,
    email,
    phone_number,
    city,
    signup_at,
    account_status,
    updated_at

FROM {{ ref('stg_users') }}

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY user_id
    ORDER BY updated_at DESC NULLS LAST
) = 1