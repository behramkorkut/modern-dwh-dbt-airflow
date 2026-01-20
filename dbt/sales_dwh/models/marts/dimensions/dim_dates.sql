-- ============================================
-- DIMENSION: Dates
-- Table de dimension calendrier complète
-- ============================================

WITH date_range AS (
    SELECT 
        generate_series(
            '2023-01-01'::date,
            '2025-12-31'::date,
            '1 day'::interval
        )::date AS date_day
),

final AS (
    SELECT
        date_day AS date_id,
        date_day,
        
        -- Date components
        EXTRACT(YEAR FROM date_day) AS year,
        EXTRACT(QUARTER FROM date_day) AS quarter,
        EXTRACT(MONTH FROM date_day) AS month,
        EXTRACT(WEEK FROM date_day) AS week_of_year,
        EXTRACT(DAY FROM date_day) AS day_of_month,
        EXTRACT(DOW FROM date_day) AS day_of_week,
        EXTRACT(DOY FROM date_day) AS day_of_year,
        
        -- Date names
        TO_CHAR(date_day, 'Month') AS month_name,
        TO_CHAR(date_day, 'Mon') AS month_name_short,
        TO_CHAR(date_day, 'Day') AS day_name,
        TO_CHAR(date_day, 'Dy') AS day_name_short,
        
        -- Useful flags
        CASE WHEN EXTRACT(DOW FROM date_day) IN (0, 6) THEN TRUE ELSE FALSE END AS is_weekend,
        CASE WHEN EXTRACT(DOW FROM date_day) BETWEEN 1 AND 5 THEN TRUE ELSE FALSE END AS is_weekday,
        
        -- Fiscal periods (assuming fiscal year = calendar year)
        CASE 
            WHEN EXTRACT(MONTH FROM date_day) BETWEEN 1 AND 3 THEN 'Q1'
            WHEN EXTRACT(MONTH FROM date_day) BETWEEN 4 AND 6 THEN 'Q2'
            WHEN EXTRACT(MONTH FROM date_day) BETWEEN 7 AND 9 THEN 'Q3'
            ELSE 'Q4'
        END AS quarter_name,
        
        -- First/last day flags
        CASE WHEN date_day = DATE_TRUNC('month', date_day) THEN TRUE ELSE FALSE END AS is_first_day_of_month,
        CASE WHEN date_day = DATE_TRUNC('month', date_day) + INTERVAL '1 month - 1 day' THEN TRUE ELSE FALSE END AS is_last_day_of_month
        
    FROM date_range
)

SELECT * FROM final
