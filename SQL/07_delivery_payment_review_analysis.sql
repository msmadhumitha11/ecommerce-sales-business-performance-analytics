
-- =====================================================
-- SCRIPT 07: DELIVERY, PAYMENT AND REVIEW ANALYSIS
-- =====================================================

USE ecommerce_analytics;

-- 1. DELIVERY PERFORMANCE OVERVIEW
SELECT
    COUNT(*) AS delivered_orders,
    ROUND(AVG(
        DATEDIFF(delivered_customer_date, purchase_timestamp)
    ), 2) AS average_delivery_days,
    ROUND(AVG(
        DATEDIFF(estimated_delivery_date, purchase_timestamp)
    ), 2) AS average_estimated_delivery_days
FROM orders
WHERE order_status = 'delivered'
  AND delivered_customer_date IS NOT NULL
  AND purchase_timestamp IS NOT NULL;

-- 2. ON-TIME VS LATE DELIVERIES
SELECT
    CASE
        WHEN delivered_customer_date <= estimated_delivery_date
        THEN 'On Time'
        ELSE 'Late'
    END AS delivery_status,
    COUNT(*) AS total_orders
FROM orders
WHERE order_status = 'delivered'
  AND delivered_customer_date IS NOT NULL
  AND estimated_delivery_date IS NOT NULL
GROUP BY delivery_status;

-- 3. LATE DELIVERY PERCENTAGE
SELECT
    COUNT(*) AS eligible_deliveries,
    SUM(delivered_customer_date > estimated_delivery_date)
        AS late_deliveries,
    ROUND(
        SUM(delivered_customer_date > estimated_delivery_date)
        * 100.0 / COUNT(*), 2
    ) AS late_delivery_percentage
FROM orders
WHERE order_status = 'delivered'
  AND delivered_customer_date IS NOT NULL
  AND estimated_delivery_date IS NOT NULL;

-- 4. AVERAGE DELIVERY DAYS BY CUSTOMER STATE
SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    ROUND(AVG(
        DATEDIFF(o.delivered_customer_date, o.purchase_timestamp)
    ), 2) AS average_delivery_days
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.delivered_customer_date IS NOT NULL
  AND o.purchase_timestamp IS NOT NULL
GROUP BY c.customer_state
ORDER BY average_delivery_days DESC;

-- 5. PAYMENT METHOD ANALYSIS
SELECT
    payment_type,
    COUNT(*) AS payment_records,
    ROUND(SUM(payment_value), 2) AS total_payment_value,
    ROUND(AVG(payment_value), 2) AS average_payment_value
FROM payments
GROUP BY payment_type
ORDER BY total_payment_value DESC;

-- 6. PAYMENT INSTALLMENT ANALYSIS
SELECT
    payment_installments,
    COUNT(*) AS payment_records,
    ROUND(AVG(payment_value), 2) AS average_payment_value
FROM payments
GROUP BY payment_installments
ORDER BY payment_installments;

-- 7. AVERAGE CUSTOMER REVIEW SCORE
SELECT
    ROUND(AVG(review_score), 2) AS average_review_score,
    COUNT(*) AS total_reviews
FROM reviews
WHERE review_score BETWEEN 1 AND 5;

-- 8. REVIEW SCORE DISTRIBUTION
SELECT
    review_score,
    COUNT(*) AS total_reviews,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM reviews
         WHERE review_score BETWEEN 1 AND 5), 2
    ) AS review_percentage
FROM reviews
WHERE review_score BETWEEN 1 AND 5
GROUP BY review_score
ORDER BY review_score;

-- 9. LOW RATING ANALYSIS
SELECT
    COUNT(*) AS total_low_reviews
FROM reviews
WHERE review_score IN (1, 2);

-- 10. DELIVERY STATUS AND REVIEW SCORE
SELECT
    CASE
        WHEN o.delivered_customer_date <= o.estimated_delivery_date
        THEN 'On Time'
        WHEN o.delivered_customer_date > o.estimated_delivery_date
        THEN 'Late'
        ELSE 'Unknown'
    END AS delivery_status,
    COUNT(r.review_id) AS total_reviews,
    ROUND(AVG(r.review_score), 2) AS average_review_score
FROM orders o
JOIN reviews r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
GROUP BY delivery_status;

-- 11. FREIGHT VALUE ANALYSIS
SELECT
    ROUND(AVG(freight_value), 2) AS average_freight_value,
    ROUND(SUM(freight_value), 2) AS total_freight_value,
    ROUND(AVG(price), 2) AS average_item_price
FROM order_items;

-- 12. FINAL PROJECT SUMMARY
SELECT
    (SELECT COUNT(*) FROM orders) AS total_orders,
    (SELECT COUNT(DISTINCT customer_unique_id)
     FROM customers) AS unique_customers,
    (SELECT ROUND(SUM(price), 2)
     FROM order_items) AS total_item_revenue,
    (SELECT COUNT(*) FROM reviews) AS total_reviews,
    (SELECT ROUND(AVG(review_score), 2)
     FROM reviews
     WHERE review_score BETWEEN 1 AND 5) AS average_review_score;
