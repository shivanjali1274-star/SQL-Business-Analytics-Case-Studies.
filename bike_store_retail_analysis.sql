-- ============================================================================
-- CASE STUDY 2: MULTI-STORE RETAIL & INVENTORY PERFORMANCE (PostgreSQL)
-- Schema: stores, orders, order_items, products, stocks
-- ============================================================================

-- 1. Top-Selling Product(s) per Store (Including Ties)
-- Business Goal: Identify highest-demand SKUs at each retail branch using DENSE_RANK()
WITH RankedProduct AS (
    SELECT 
        s.store_name,
        p.product_name,
        SUM(oi.quantity) AS quantity_sold,
        DENSE_RANK() OVER (
            PARTITION BY s.store_name 
            ORDER BY SUM(oi.quantity) DESC
        ) AS rnk
    FROM stores s
    INNER JOIN orders o ON s.store_id = o.store_id
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    INNER JOIN products p ON oi.product_id = p.product_id
    GROUP BY s.store_name, p.product_name
)
SELECT 
    store_name,
    product_name,
    quantity_sold
FROM RankedProduct
WHERE rnk = 1
ORDER BY store_name, product_name;


-- 2. Quarterly Net Sales & Store Performance Ranking
-- Business Goal: Track net revenue after discounts per quarter and rank branch performance
WITH QuarterlySales AS (
    SELECT 
        TO_CHAR(o.order_date, 'YYYY-Q') AS year_quarter,
        s.store_name,
        ROUND(SUM(oi.quantity * oi.list_price * (1 - oi.discount))::numeric, 2) AS total_sales
    FROM stores s
    INNER JOIN orders o ON s.store_id = o.store_id
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY TO_CHAR(o.order_date, 'YYYY-Q'), s.store_name
)
SELECT 
    year_quarter,
    store_name,
    total_sales,
    RANK() OVER (
        PARTITION BY year_quarter 
        ORDER BY total_sales DESC
    ) AS performance_rank
FROM QuarterlySales
ORDER BY year_quarter, performance_rank;


-- 3. Inventory Stock vs. Sales Velocity Check
-- Business Goal: Compare current on-hand stock against cumulative units sold to flag restock risks
SELECT 
    s.store_name,
    p.product_name,
    COALESCE(st.quantity, 0) AS current_stock,
    COALESCE(SUM(oi.quantity), 0) AS total_units_sold
FROM stores s
CROSS JOIN products p
LEFT JOIN stocks st 
    ON s.store_id = st.store_id 
    AND p.product_id = st.product_id
LEFT JOIN orders o 
    ON s.store_id = o.store_id
LEFT JOIN order_items oi 
    ON o.order_id = oi.order_id 
    AND p.product_id = oi.product_id
GROUP BY s.store_name, p.product_name, st.quantity
ORDER BY s.store_name, total_units_sold DESC;
