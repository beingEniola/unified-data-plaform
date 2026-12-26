SELECT DISTINCT
    TRIM(shift_id) AS shift_id,
    TRIM(courier_id) AS courier_id,
    INITCAP(TRIM(city)) AS city,
    LOWER(TRIM(vehicle_type)) AS vehicle_type,

    CAST(shift_start_ts AS TIMESTAMP_NTZ) AS shift_start_ts,
    CAST(shift_end_ts AS TIMESTAMP_NTZ) AS shift_end_ts,

    CAST(base_hourly_rate AS NUMBER(12,2)) AS base_hourly_rate,
    CAST(peak_bonus_per_order AS NUMBER(12,2)) AS peak_bonus_per_order,

    CAST(load_time AS TIMESTAMP_NTZ) AS load_time

FROM {{ source('spreadsheets', 'courier_shifts_incentives') }}