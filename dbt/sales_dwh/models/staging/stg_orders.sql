-- ============================================
-- STAGING: Orders
-- Nettoyage et typage des commandes
-- ============================================

WITH source AS (
    SELECT * FROM {{ source('raw', 'raw_orders') }}
),

cleaned AS (
    SELECT
        order_id,
        customer_id,
        product_id,
        store_id,
        order_date,
        quantity,
        unit_price,
        discount_percent,
        shipping_cost,
        payment_method,
        order_status,
        
        -- Calculs
        ROUND(quantity * unit_price, 2) AS gross_amount,
        ROUND(quantity * unit_price * (discount_percent / 100), 2) AS discount_amount,
        ROUND(quantity * unit_price * (1 - discount_percent / 100) + shipping_cost, 2) AS total_amount,
        
        CURRENT_TIMESTAMP AS loaded_at
    FROM source
    WHERE order_id IS NOT NULL
      AND quantity > 0
      AND unit_price > 0
      AND order_status IN ('Completed', 'Returned', 'Cancelled')
)

SELECT * FROM cleaned