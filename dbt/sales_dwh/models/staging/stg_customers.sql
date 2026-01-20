-- ============================================
-- STAGING: Customers
-- Nettoyage et typage des données clients
-- ============================================

WITH source AS (
    SELECT * FROM {{ source('raw', 'raw_customers') }}
),

cleaned AS (
    SELECT
        customer_id,
        TRIM(first_name) AS first_name,
        TRIM(last_name) AS last_name,
        LOWER(TRIM(email)) AS email,
        phone,
        address,
        city,
        country,
        postal_code,
        registration_date,
        customer_segment,
        CURRENT_TIMESTAMP AS loaded_at
    FROM source
    WHERE customer_id IS NOT NULL
)

SELECT * FROM cleaned
