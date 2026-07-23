/*
===============================================================================
PHASE 3.5: DATA ENGINEERING (ETL PIPELINE)
Project: Brazilian E-Commerce Business Analysis
RDBMS: PostgreSQL
===============================================================================
*/

-- IMPORTANT: The ON CONFLICT DO NOTHING clause prevents duplicate primary key errors during bulk inserts.

-- 1. Load Customers (Independent table - No foreign key dependencies)
INSERT INTO customers
SELECT 
    customer_id, 
    customer_unique_id, 
    customer_zip_code_prefix, 
    customer_city, 
    customer_state
FROM olist_customers_dataset
ON CONFLICT (customer_id) DO NOTHING;

-- 2. Load Products (Independent table)
-- Data Scrubbing: Use TRIM to remove whitespaces, and CASE to handle empty strings before casting to INTEGER
INSERT INTO products
SELECT 
    product_id, 
    product_category_name, 
    CASE WHEN product_name_lenght IS NULL OR TRIM(product_name_lenght::TEXT) = '' THEN NULL ELSE product_name_lenght::NUMERIC::INTEGER END, 
    CASE WHEN product_description_lenght IS NULL OR TRIM(product_description_lenght::TEXT) = '' THEN NULL ELSE product_description_lenght::NUMERIC::INTEGER END, 
    CASE WHEN product_photos_qty IS NULL OR TRIM(product_photos_qty::TEXT) = '' THEN NULL ELSE product_photos_qty::NUMERIC::INTEGER END, 
    CASE WHEN product_weight_g IS NULL OR TRIM(product_weight_g::TEXT) = '' THEN NULL ELSE product_weight_g::NUMERIC::INTEGER END, 
    CASE WHEN product_length_cm IS NULL OR TRIM(product_length_cm::TEXT) = '' THEN NULL ELSE product_length_cm::NUMERIC::INTEGER END, 
    CASE WHEN product_height_cm IS NULL OR TRIM(product_height_cm::TEXT) = '' THEN NULL ELSE product_height_cm::NUMERIC::INTEGER END, 
    CASE WHEN product_width_cm IS NULL OR TRIM(product_width_cm::TEXT) = '' THEN NULL ELSE product_width_cm::NUMERIC::INTEGER END
FROM olist_products_dataset
ON CONFLICT (product_id) DO NOTHING;

-- 3. Load Sellers (Independent table)
INSERT INTO sellers
SELECT 
    seller_id, 
    seller_zip_code_prefix, 
    seller_city, 
    seller_state
FROM olist_sellers_dataset
ON CONFLICT (seller_id) DO NOTHING;

-- 4. Load Orders (Dependent table - Must load after Customers)
-- Data Scrubbing: Prevent "invalid input syntax for type timestamp" error by using NULLIF for empty strings
INSERT INTO orders
SELECT 
    order_id, 
    customer_id, 
    order_status, 
    NULLIF(order_purchase_timestamp, '')::TIMESTAMP, 
    NULLIF(order_approved_at, '')::TIMESTAMP, 
    NULLIF(order_delivered_carrier_date, '')::TIMESTAMP, 
    NULLIF(order_delivered_customer_date, '')::TIMESTAMP, 
    NULLIF(order_estimated_delivery_date, '')::TIMESTAMP
FROM olist_orders_dataset
ON CONFLICT (order_id) DO NOTHING;

-- 5. Load Order Items (Junction table - Depends on Orders, Products, Sellers)
-- Data Quality Check: Use INNER JOIN to ensure only valid items are imported 
-- where order_id, product_id, and seller_id exist in their respective parent tables!
INSERT INTO order_items
SELECT 
    i.order_id, 
    i.order_item_id::INTEGER, 
    i.product_id, 
    i.seller_id, 
    NULLIF(i.shipping_limit_date, '')::TIMESTAMP, 
    i.price::NUMERIC, 
    i.freight_value::NUMERIC
FROM olist_order_items_dataset i
JOIN orders o ON i.order_id = o.order_id
JOIN products p ON i.product_id = p.product_id
JOIN sellers s ON i.seller_id = s.seller_id
ON CONFLICT (order_id, order_item_id) DO NOTHING;
