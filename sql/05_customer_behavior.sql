/*
===============================================================================
PHASE 5: ADVANCED BUSINESS ANALYSIS (CUSTOMER BEHAVIOR)
Project: Brazilian E-Commerce Business Analysis
RDBMS: PostgreSQL
===============================================================================
*/

-- 1. Order Frequency Analysis
-- Identifying how many times unique customers purchase from Olist.
WITH customer_frequency AS (
    SELECT 
        c.customer_unique_id,
        COUNT(o.order_id) AS total_orders
    FROM olist_orders_dataset o
    JOIN olist_customers_dataset c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT 
    total_orders,
    COUNT(customer_unique_id) AS number_of_customers
FROM customer_frequency
GROUP BY total_orders
ORDER BY total_orders;
-- Result Insight: 90,557 customers bought only once. Only ~2,800 customers bought 2 or more times.
-- The retention rate is extremely low (~97% are one-time buyers).

-- 2. Top Spenders
-- Identifying the top 5 customers who spent the most money.
SELECT
    c.customer_unique_id,
    SUM(p.payment_value) AS total_spent
FROM olist_order_payments_dataset p
JOIN olist_orders_dataset o ON p.order_id = o.order_id
JOIN olist_customers_dataset c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id
ORDER BY total_spent DESC
LIMIT 5;
-- Result: The top spender (0a0a92112bd4c708ca5fde585afaa872) spent 13,664.08 BRL.
