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
    EXTRACT(DAY FROM (order_delivered_customer_date::TIMESTAMP - order_purchase_timestamp::TIMESTAMP))
) AS avg_delivery_days
FROM olist_orders_dataset
WHERE order_status = 'delivered'
AND order_delivered_customer_date != '' 
AND order_purchase_timestamp != '';
-- Result: ~12.09 days

-- 2. Late Delivery Rate
-- Identifying the number of late deliveries and their percentage against total successful orders.
-- An order is late if the actual delivery date exceeds the estimated delivery date.
SELECT 
    COUNT(*) AS late_deliveries,
    ROUND((COUNT(*)::NUMERIC / (SELECT COUNT(*) FROM olist_orders_dataset WHERE order_status = 'delivered' AND order_delivered_customer_date != '')) * 100, 2) AS late_delivery_rate_percent
FROM olist_orders_dataset
WHERE order_status = 'delivered'
AND order_delivered_customer_date != '' 
AND order_estimated_delivery_date != ''
AND order_delivered_customer_date::TIMESTAMP > order_estimated_delivery_date::TIMESTAMP;
-- Result: 7,826 late deliveries (8.11%)
