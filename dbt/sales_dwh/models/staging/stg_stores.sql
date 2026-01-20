-- ============================================
-- STAGING: Stores
-- Nettoyage et typage des données magasins
-- ============================================

WITH source AS (
    SELECT * FROM {{ source('raw', 'raw_stores') }}
),

cleaned AS (
    SELECT
        store_id,
        TRIM(store_name) AS store_name,
        TRIM(store_type) AS store_type,
        city,
        country,
        opening_date,
        surface_m2,
        CURRENT_TIMESTAMP AS loaded_at
    FROM source
    WHERE store_id IS NOT NULL
)

SELECT * FROM cleaned
