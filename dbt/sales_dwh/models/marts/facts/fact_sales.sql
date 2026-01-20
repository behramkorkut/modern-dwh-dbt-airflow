-- ============================================
-- FACT TABLE: Sales
-- Table de fait centrale du Star Schema
-- Contient toutes les métriques de ventes
-- ============================================

WITH orders AS (
    SELECT * FROM {{ ref('stg_orders') }}
),

products AS (
    SELECT 
        product_id,
        cost_price
    FROM {{ ref('stg_products') }}
),

final AS (
    SELECT
        -- Surrogate key
        o.order_id AS sales_id,
        
        -- Foreign keys (liens vers les dimensions)
        o.customer_id,
        o.product_id,
        o.store_id,
        o.order_date::date AS date_id,
        
        -- Date/Time attributes
        o.order_date,
        EXTRACT(YEAR FROM o.order_date) AS order_year,
        EXTRACT(QUARTER FROM o.order_date) AS order_quarter,
        EXTRACT(MONTH FROM o.order_date) AS order_month,
        EXTRACT(DAY FROM o.order_date) AS order_day,
        EXTRACT(HOUR FROM o.order_date) AS order_hour,
        
        -- Order attributes
        o.quantity,
        o.unit_price,
        o.discount_percent,
        o.shipping_cost,
        o.payment_method,
        o.order_status,
        
        -- Calculated measures (métriques)
        o.gross_amount,
        o.discount_amount,
        o.total_amount,
        
        -- Cost and profit calculations
        p.cost_price,
        (o.quantity * p.cost_price) AS total_cost,
        (o.total_amount - (o.quantity * p.cost_price)) AS profit,
        
        -- Profit margin percentage
        CASE 
            WHEN o.total_amount > 0 THEN 
                ROUND(((o.total_amount - (o.quantity * p.cost_price)) / o.total_amount * 100)::numeric, 2)
            ELSE 0
        END AS profit_margin_percent,
        
        -- Flags
        CASE WHEN o.order_status = 'Completed' THEN TRUE ELSE FALSE END AS is_completed,
        CASE WHEN o.order_status = 'Returned' THEN TRUE ELSE FALSE END AS is_returned,
        CASE WHEN o.order_status = 'Cancelled' THEN TRUE ELSE FALSE END AS is_cancelled,
        CASE WHEN o.discount_percent > 0 THEN TRUE ELSE FALSE END AS has_discount,
        
        -- Timestamps
        o.loaded_at AS created_at,
        CURRENT_TIMESTAMP AS updated_at
        
    FROM orders o
    LEFT JOIN products p ON o.product_id = p.product_id
)

SELECT * FROM final
