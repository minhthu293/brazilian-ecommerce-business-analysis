/*
===============================================================================
PHASE 5: ADVANCED BUSINESS ANALYSIS (LOGISTICS)
Project: Brazilian E-Commerce Business Analysis
RDBMS: PostgreSQL
===============================================================================
*/

-- 1. Average Delivery Time
-- Calculating the average number of days it takes for an order to be delivered.
SELECT AVG(
    EXTRACT(DAY FROM (order_delivered_customer_date - order_purchase_timestamp))
) AS avg_delivery_days
FROM orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL 
AND order_purchase_timestamp IS NOT NULL;
-- Result: ~12.09 days

-- 2. Late Delivery Rate
-- Identifying the number of late deliveries and their percentage against total successful orders.
-- An order is late if the actual delivery date exceeds the estimated delivery date.
SELECT 
    COUNT(*) AS late_deliveries,
    ROUND((COUNT(*)::NUMERIC / (SELECT COUNT(*) FROM orders WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL)) * 100, 2) AS late_delivery_rate_percent
FROM orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL 
AND order_estimated_delivery_date IS NOT NULL
AND order_delivered_customer_date > order_estimated_delivery_date;
-- Result: 7,826 late deliveries (8.11%)
