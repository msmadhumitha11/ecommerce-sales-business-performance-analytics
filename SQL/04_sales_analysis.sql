
-- =====================================================
-- SCRIPT 04: SALES ANALYSIS
-- =====================================================

USE ecommerce_analytics;

-- 1. OVERALL SALES KPIs
SELECT
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(price), 2) AS total_item_revenue,
    ROUND(AVG(price), 2) AS average_item_price,
    ROUND(SUM(freight_value), 2) AS total_freight
FROM order_items;

-- 2. MONTHLY SALES TREND
SELECT
    DATE_FORMAT(o.purchase_timestamp, '%Y-%m') AS sales_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS monthly_item_revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.purchase_timestamp IS NOT NULL
GROUP BY DATE_FORMAT(o.purchase_timestamp, '%Y-%m')
ORDER BY sales_month;

-- 3. YEARLY SALES TREND
SELECT
    YEAR(o.purchase_timestamp) AS sales_year,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS yearly_item_revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.purchase_timestamp IS NOT NULL
GROUP BY YEAR(o.purchase_timestamp)
ORDER BY sales_year;

-- 4. ORDER STATUS ANALYSIS
SELECT
    order_status,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders), 2
    ) AS order_percentage
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- 5. DAILY SALES TREND
SELECT
    DATE(o.purchase_timestamp) AS order_date,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS daily_item_revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.purchase_timestamp IS NOT NULL
GROUP BY DATE(o.purchase_timestamp)
ORDER BY order_date;

-- 6. AVERAGE ORDER VALUE
SELECT
    ROUND(SUM(order_revenue) / COUNT(*), 2) AS average_order_value
FROM (
    SELECT order_id, SUM(price) AS order_revenue
    FROM order_items
    GROUP BY order_id
) AS order_totals;

-- 7. TOP 10 ORDERS BY ITEM REVENUE
SELECT
    order_id,
    ROUND(SUM(price), 2) AS item_revenue
FROM order_items
GROUP BY order_id
ORDER BY item_revenue DESC
LIMIT 10;

-- 8. MONTHLY ORDER VOLUME
SELECT
    DATE_FORMAT(purchase_timestamp, '%Y-%m') AS sales_month,
    COUNT(*) AS total_orders
FROM orders
WHERE purchase_timestamp IS NOT NULL
GROUP BY DATE_FORMAT(purchase_timestamp, '%Y-%m')
ORDER BY sales_month;
