-- ============================================
-- DIMENSION: Products
-- Table de dimension produits enrichie
-- ============================================

WITH products AS (
    SELECT * FROM {{ ref('stg_products') }}
),

product_sales AS (
    SELECT
        product_id,
        COUNT(DISTINCT order_id) AS total_orders,
        SUM(quantity) AS total_quantity_sold,
        SUM(total_amount) AS total_revenue
    FROM {{ ref('stg_orders') }}
    WHERE order_status = 'Completed'
    GROUP BY product_id
),

final AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,
        p.subcategory,
        p.brand,
        p.unit_price,
        p.cost_price,
        p.margin_percent,
        p.weight_kg,
        p.is_active,
        
        -- Métriques de vente
        COALESCE(s.total_orders, 0) AS total_orders,
        COALESCE(s.total_quantity_sold, 0) AS total_quantity_sold,
        COALESCE(s.total_revenue, 0) AS total_revenue,
        
        -- Classification
        CASE 
            WHEN COALESCE(s.total_revenue, 0) > 50000 THEN 'Top Seller'
            WHEN COALESCE(s.total_revenue, 0) > 10000 THEN 'Good Seller'
            WHEN COALESCE(s.total_revenue, 0) > 0 THEN 'Low Seller'
            ELSE 'Never Sold'
        END AS product_performance,
        
        -- Timestamps
        p.loaded_at AS created_at,
        CURRENT_TIMESTAMP AS updated_at
    FROM products p
    LEFT JOIN product_sales s ON p.product_id = s.product_id
)

SELECT * FROM final
