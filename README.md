# Brazilian E-Commerce Business Analytics (Olist Dataset)

## Project Overview
This project analyzes the real-world dataset of Olist, the largest department store in Brazilian marketplaces.
The goal is to analyze business aspects (Sales, Customers, Sellers, Delivery) to derive actionable insights and strategic recommendations.

---

## Phase 1: Data Understanding
The dataset consists of 9 core tables that are highly interconnected:

1. **olist_customers_dataset**: Contains customer identification and location data.
2. **olist_orders_dataset**: Core order information (purchase timestamps, order status). Links to `customers` via `customer_id`.
3. **olist_products_dataset**: Product catalog information.
4. **olist_sellers_dataset**: Contains seller identification and location data.
5. **olist_order_items_dataset**: Junction table containing itemized details for each order. Links to `orders`, `products`, and `sellers`.
6. **olist_order_payments_dataset**: Order payment transactions.
7. **olist_order_reviews_dataset**: Customer reviews and satisfaction scores for orders.
8. **olist_geolocation_dataset**: Geographical coordinates mapped to zip codes.
9. **product_category_name_translation**: Translates product categories from Portuguese to English.

---

## Phase 2: Data Cleaning
In this phase, raw CSV files were imported into a staging environment for rigorous quality checks using SQL:
- **Null Value Treatment**: Investigated missing values in order timestamps, distinguishing between true missing data (`NULL`) and empty strings (`''`). This revealed the natural drop-off in the delivery funnel (e.g., shipped vs. delivered).
- **Duplicate Checks**: Validated the strict uniqueness of Primary Keys (e.g., `order_id`).
- **Data Inconsistency**: Analyzed the distribution of `order_status` to ensure only valid, completed transactions are used for downstream financial calculations.

*Code Reference: [01_data_cleaning.sql](sql/01_data_cleaning.sql)*

---

## Phase 3: Database Design (Schema)
After cleaning, a robust relational database schema was designed in PostgreSQL to ensure data integrity and query optimization:
- **Data Type Optimization**: Enforced correct data types, such as mapping dates to `TIMESTAMP` and converting zero-leading Brazilian zip codes to `VARCHAR(10)` instead of integers. Optimized 32-character Hexadecimal UUIDs as `VARCHAR(32)`.
- **Constraint Enforcement**: Defined Primary Keys for all tables. For junction tables like `order_items`, implemented a **Composite Primary Key** (`order_id`, `order_item_id`) to prevent duplicate entry errors.
- **Relational Integrity**: Established Foreign Key (`FK`) relationships to connect `orders`, `customers`, `products`, and `sellers`, paving the way for complex JOIN operations.

*Code Reference: [02_database_schema.sql](sql/02_database_schema.sql)*

---

## Phase 4: Exploratory Data Analysis (EDA)
Conducted foundational SQL queries to establish the business's baseline metrics.

**Key Findings & Insights:**
- **System Scale**: 99,441 Customers, 3,095 Sellers, and 32,951 Products.
- **Total Revenue**: 15,865,727 BRL (Excluding canceled orders).
- **Average Order Value (AOV)**: ~160.56 BRL per order.
- **Seasonality & Time Span**: The dataset spans from Sept 2016 to Oct 2018. The peak sales month was **November 2017 (7,507 orders)**, strongly correlating with Black Friday campaign impacts.

*Code Reference: [03_eda.sql](sql/03_eda.sql)*

---

## Phase 5: Advanced Business Analysis (Logistics)
Deep dived into the logistics performance to evaluate operational efficiency, a critical component given Brazil's expansive geography.

**Key Findings & Insights:**
- **Average Delivery Time**: Calculated via timestamp extraction (`EXTRACT(DAY)` from intervals), revealing an average delivery duration of **12.1 days**.
- **Late Delivery Rate**: Utilized subqueries and arithmetic casting to determine that **7,826 orders (8.11%)** were delivered later than the estimated date, highlighting a significant area for operational improvement.
- **Data Scrubbing**: Implemented rigorous `WHERE` conditions to filter out empty strings `''` prior to timestamp casting, preventing fatal SQL execution errors and ensuring calculation accuracy.

*Code Reference: [04_logistics_analysis.sql](sql/04_logistics_analysis.sql)*

## Phase 5.2: Customer Behavior Analysis
Analyzed purchasing patterns to evaluate customer loyalty and lifetime value.

**Key Findings & Insights:**
- **Customer Retention Crisis**: Out of ~93,000 unique customers, **90,557 (over 97%) made only a single purchase**. Olist operates primarily as a one-off acquisition channel rather than a destination for loyal, returning shoppers.
- **Top Spenders**: The highest lifetime value (LTV) customer spent **13,664.08 BRL**, which is significantly higher than the average order value (~160 BRL), indicating the presence of wholesale buyers or B2B transactions.
- **Technical Implementation**: Mastered **Common Table Expressions (CTEs)** to perform multi-level aggregations and joined 3 different tables to establish accurate financial profiles per unique individual.

*Code Reference: [05_customer_behavior.sql](sql/05_customer_behavior.sql)*
