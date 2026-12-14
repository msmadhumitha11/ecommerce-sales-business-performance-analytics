
-- =====================================================
-- PROJECT: E-COMMERCE SALES, CUSTOMER & DELIVERY ANALYTICS
-- SCRIPT 03: DATA QUALITY CHECKS
-- =====================================================

USE ecommerce_analytics;

-- 1. ROW COUNTS OF ALL TABLES
SELECT 'orders' AS table_name, COUNT(*) AS total_rows FROM orders
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'reviews', COUNT(*) FROM reviews
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'category_translation', COUNT(*) FROM category_translation;

-- 2. CHECK MISSING VALUES IN ORDERS
SELECT
    COUNT(*) AS total_orders,
    SUM(order_id IS NULL) AS missing_order_id,
    SUM(customer_id IS NULL) AS missing_customer_id,
    SUM(order_status IS NULL) AS missing_order_status
FROM orders;

-- 3. CHECK DUPLICATE ORDER IDs
SELECT order_id, COUNT(*) AS occurrences
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- 4. CHECK DUPLICATE CUSTOMER IDs
SELECT customer_id, COUNT(*) AS occurrences
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- 5. CHECK ORDER STATUSES
SELECT order_status, COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- 6. CHECK PAYMENT TYPES
SELECT payment_type, COUNT(*) AS total_payments
FROM payments
GROUP BY payment_type
ORDER BY total_payments DESC;

-- 7. CHECK INVALID REVIEW SCORES
SELECT *
FROM reviews
WHERE review_score IS NULL
   OR review_score NOT BETWEEN 1 AND 5;

-- 8. CHECK NEGATIVE ITEM PRICES
SELECT *
FROM order_items
WHERE price < 0 OR freight_value < 0;

-- 9. CHECK UNMATCHED ORDER ITEMS
SELECT oi.*
FROM order_items oi
LEFT JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

-- 10. CHECK UNMATCHED CUSTOMER RECORDS
SELECT o.order_id, o.customer_id
FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;
