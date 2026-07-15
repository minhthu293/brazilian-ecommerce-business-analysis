/*
===============================================================================
PHASE 2: DATA CLEANING
Project: Brazilian E-Commerce Business Analysis
RDBMS: PostgreSQL
===============================================================================
*/

-- 1. Check for Missing Values (NULL or Empty Strings) in Time-related Columns
-- Identify the number of orders missing critical timestamp data across the delivery funnel.
SELECT
    COUNT(*) AS total_orders,
    SUM(CASE WHEN order_approved_at IS NULL OR order_approved_at = '' THEN 1 ELSE 0 END) AS null_approved,
    SUM(CASE WHEN order_delivered_carrier_date IS NULL OR order_delivered_carrier_date = '' THEN 1 ELSE 0 END) AS null_carrier,
    SUM(CASE WHEN order_delivered_customer_date IS NULL OR order_delivered_customer_date = '' THEN 1 ELSE 0 END) AS null_customer,
    SUM(CASE WHEN order_estimated_delivery_date IS NULL OR order_estimated_delivery_date = '' THEN 1 ELSE 0 END) AS null_estimated
FROM olist_orders_dataset;


-- 2. Check for Duplicates in Primary Key (order_id)
-- Ensure order_id is strictly unique and contains no duplicate records.
SELECT order_id
FROM olist_orders_dataset
GROUP BY order_id
HAVING COUNT(*) > 1;


-- 3. Check for Data Inconsistency in Order Status
-- Analyze the distribution of order statuses to identify anomalies (e.g., canceled or unavailable orders).
SELECT order_status, COUNT(*) AS status_count
FROM olist_orders_dataset
GROUP BY order_status
ORDER BY status_count DESC;
