-- ============================================
-- STAGING: Products
-- Nettoyage et typage des données produits
-- ============================================

WITH source AS (
    SELECT * FROM {{ source('raw', 'raw_products') }}
),

cleaned AS (
    SELECT
        product_id,
        TRIM(product_name) AS product_name,
        TRIM(category) AS category,
        TRIM(subcategory) AS subcategory,
        TRIM(brand) AS brand,
        unit_price,
        cost_price,
        ROUND((unit_price - cost_price) / unit_price * 100, 2) AS margin_percent,
        weight_kg,
        is_active,
        CURRENT_TIMESTAMP AS loaded_at
    FROM source
    WHERE product_id IS NOT NULL
      AND unit_price > 0
)

SELECT * FROM cleaned
