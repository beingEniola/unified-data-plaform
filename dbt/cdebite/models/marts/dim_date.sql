
WITH order_dates AS (

    SELECT
        MIN(TO_DATE(placed_at)) AS min_date,
        MAX(TO_DATE(placed_at)) AS max_date

    FROM {{ ref('stg_orders') }}

),

date_spine AS (

    SELECT
        DATEADD(
            DAY,
            SEQ4(),
            o.min_date
        ) AS date_day

    FROM order_dates o,
         TABLE(
             GENERATOR(ROWCOUNT => 10000)
         )

    WHERE o.min_date IS NOT NULL
      AND DATEADD(DAY, SEQ4(), o.min_date) <= o.max_date

),

date_attributes AS (

    SELECT
        TO_NUMBER(TO_CHAR(date_day, 'YYYYMMDD')) AS date_key,

        date_day AS full_date,

        DAY(date_day) AS day_of_month,

        DAYOFWEEKISO(date_day) AS day_of_week,

        DAYNAME(date_day) AS day_name,

        WEEKOFYEAR(date_day) AS week_of_year,

        MONTH(date_day) AS month_number,

        MONTHNAME(date_day) AS month_name,

        QUARTER(date_day) AS quarter_number,

        YEAR(date_day) AS year_number,

        CASE
            WHEN DAYOFWEEKISO(date_day) IN (6, 7)
                THEN TRUE
            ELSE FALSE
        END AS is_weekend

    FROM date_spine

)

SELECT *
FROM date_attributes