-- ============================================
-- DIMENSION: Stores
-- Table de dimension magasins enrichie
-- ============================================

WITH stores AS (
    SELECT * FROM {{ ref('stg_stores') }}
),

store_performance AS (
    SELECT
        store_id,
        COUNT(DISTINCT order_id) AS total_orders,
        COUNT(DISTINCT customer_id) AS unique_customers,
        SUM(total_amount) AS total_revenue
    FROM {{ ref('stg_orders') }}
    WHERE order_status = 'Completed'
    GROUP BY store_id
),

final AS (
    SELECT
        s.store_id,
        s.store_name,
        s.store_type,
        s.city,
        s.country,
        s.opening_date,
        s.surface_m2,
        
        -- Métriques
        COALESCE(p.total_orders, 0) AS total_orders,
        COALESCE(p.unique_customers, 0) AS unique_customers,
        COALESCE(p.total_revenue, 0) AS total_revenue,
        
        -- Calculs
        CASE 
            WHEN COALESCE(p.total_revenue, 0) > 500000 THEN 'High Performing'
            WHEN COALESCE(p.total_revenue, 0) > 200000 THEN 'Medium Performing'
            ELSE 'Low Performing'
        END AS store_performance,
        
        EXTRACT(YEAR FROM AGE(CURRENT_DATE, s.opening_date)) AS store_age_years,
        
        -- Timestamps
        s.loaded_at AS created_at,
        CURRENT_TIMESTAMP AS updated_at
    FROM stores s
    LEFT JOIN store_performance p ON s.store_id = p.store_id
)

SELECT * FROM final
