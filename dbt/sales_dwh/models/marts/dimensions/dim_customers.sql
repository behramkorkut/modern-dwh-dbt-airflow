-- ============================================
-- DIMENSION: Customers
-- Table de dimension clients enrichie
-- ============================================

WITH customers AS (
    SELECT * FROM {{ ref('stg_customers') }}
),

customer_metrics AS (
    SELECT
        customer_id,
        COUNT(DISTINCT order_id) AS lifetime_orders,
        SUM(total_amount) AS lifetime_revenue,
        AVG(total_amount) AS avg_order_value,
        MIN(order_date) AS first_order_date,
        MAX(order_date) AS last_order_date
    FROM {{ ref('stg_orders') }}
    WHERE order_status = 'Completed'
    GROUP BY customer_id
),

final AS (
    SELECT
        c.customer_id,
        c.first_name,
        c.last_name,
        c.first_name || ' ' || c.last_name AS full_name,
        c.email,
        c.phone,
        c.address,
        c.city,
        c.country,
        c.postal_code,
        c.registration_date,
        c.customer_segment,
        
        -- Métriques
        COALESCE(m.lifetime_orders, 0) AS lifetime_orders,
        COALESCE(m.lifetime_revenue, 0) AS lifetime_revenue,
        COALESCE(m.avg_order_value, 0) AS avg_order_value,
        m.first_order_date,
        m.last_order_date,
        
        -- Calculs dérivés
        CASE 
            WHEN m.last_order_date >= CURRENT_DATE - INTERVAL '90 days' THEN 'Active'
            WHEN m.last_order_date >= CURRENT_DATE - INTERVAL '180 days' THEN 'At Risk'
            WHEN m.last_order_date IS NOT NULL THEN 'Churned'
            ELSE 'Never Purchased'
        END AS customer_status,
        
        -- Timestamps
        c.loaded_at AS created_at,
        CURRENT_TIMESTAMP AS updated_at
    FROM customers c
    LEFT JOIN customer_metrics m ON c.customer_id = m.customer_id
)

SELECT * FROM final
