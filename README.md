# Brazilian E-Commerce Business Analytics (Olist Dataset)

## Business Problem (Project Overview)
Olist, one of Brazil's largest e-commerce marketplaces, connects thousands of sellers and customers nationwide. Business stakeholders require data-driven insights into sales performance, customer purchasing behavior, and logistics efficiency to improve profitability and customer satisfaction.

This project builds a robust relational database in PostgreSQL and applies advanced SQL analytics to transform raw transactional data into actionable business insights.

## Project Highlights
- **Designed a relational database** across 9 interconnected tables to ensure data integrity.
- **Analyzed nearly 100,000 e-commerce orders** using PostgreSQL.
- **Built logistics performance metrics** and deep-dived into customer behavior analysis.
- **Applied advanced SQL techniques** including Common Table Expressions (CTEs), multi-table JOINs, data scrubbing, and composite primary keys.
- **Generated actionable business recommendations** for marketing, logistics, and customer retention.

## Skills Demonstrated
- SQL
- PostgreSQL
- Relational Database Design
- Data Cleaning
- ETL
- Common Table Expressions (CTEs)
- Multi-table JOINs
- Power BI
- Business Analytics
- Customer Analytics

## Dataset Overview
**Source:** Olist Brazilian E-commerce Dataset (Kaggle)  
**Coverage:** September 2016 - October 2018  

**Volume:**
- ~100K Orders
- ~99K Customers
- ~3K Sellers
- ~33K Products

**Core Tables Analyzed:**
- `customers`
- `orders`
- `order_items`
- `order_payments`
- `order_reviews`
- `products`
- `sellers`

---

## Entity-Relationship Diagram (ERD)
The database schema follows a relational model centered around the `orders` table.

```mermaid
erDiagram
    customers ||--o{ orders : "places"
    orders ||--o{ order_items : "contains"
    orders ||--o{ order_payments : "paid via"
    orders ||--o{ order_reviews : "receives"
    products ||--o{ order_items : "included in"
    sellers ||--o{ order_items : "fulfills"
    
    customers {
        varchar(32) customer_id PK
        varchar(32) customer_unique_id
    }
    orders {
        varchar(32) order_id PK
        varchar(32) customer_id FK
        varchar(50) order_status
    }
    products {
        varchar(32) product_id PK
    }
    sellers {
        varchar(32) seller_id PK
    }
    order_items {
        varchar(32) order_id PK, FK
        int order_item_id PK
        varchar(32) product_id FK
        varchar(32) seller_id FK
    }
    order_payments {
        varchar(32) order_id PK, FK
        int payment_sequential PK
    }
```
*(Note: Diagram simplified to show core Primary and Foreign Key relationships)*

---

## Phase 1: Data Understanding
The dataset consists of 9 core tables that are highly interconnected. We mapped out the relationships between Customers, Orders, Products, Sellers, and Payments to prepare for database modeling.

## Phase 2: Data Cleaning
In this phase, raw CSV files were imported into a staging environment for rigorous quality checks using SQL:
- **Null Value Treatment**: Investigated missing values in order timestamps, distinguishing between true missing data (`NULL`) and empty strings (`''`). This revealed the natural drop-off in the delivery funnel (e.g., shipped vs. delivered).
- **Duplicate Checks**: Validated the strict uniqueness of Primary Keys (e.g., `order_id`).
- **Data Inconsistency**: Analyzed the distribution of `order_status` to ensure only valid, completed transactions are used for downstream financial calculations.

*Code Reference: [02_data_cleaning.sql](sql/02_data_cleaning.sql)*

---

## Phase 3: Database Design (Schema)
After cleaning, a robust relational database schema was designed in PostgreSQL to ensure data integrity and query optimization:
- **Data Type Optimization**: Enforced correct data types, such as mapping dates to `TIMESTAMP` and converting zero-leading Brazilian zip codes to `VARCHAR(10)` instead of integers. Optimized 32-character Hexadecimal UUIDs as `VARCHAR(32)`.
- **Constraint Enforcement**: Defined Primary Keys for all tables. For junction tables like `order_items`, implemented a **Composite Primary Key** (`order_id`, `order_item_id`) to prevent duplicate entry errors.
- **Relational Integrity**: Established Foreign Key (`FK`) relationships to connect `orders`, `customers`, `products`, and `sellers`, paving the way for complex JOIN operations.

*Code Reference: [03_database_schema.sql](sql/03_database_schema.sql)*

---

## Phase 3.5: Data Engineering (ETL Pipeline)
Developed an ETL (Extract, Transform, Load) script to migrate data from raw CSV staging tables into the strict production schema.
- **Data Scrubbing on the Fly**: Utilized `NULLIF()` to dynamically convert empty strings `''` into true `NULL` values during the `INSERT` process, preventing fatal casting errors for `TIMESTAMP` and `INTEGER` columns.
- **Referential Integrity Validation**: Employed `INNER JOIN` during the loading of the `order_items` junction table to silently filter out orphaned records (e.g., items linked to a deleted product or seller), ensuring 100% foreign key compliance.
- **Conflict Resolution**: Implemented `ON CONFLICT DO NOTHING` to elegantly handle duplicate primary keys during bulk inserts.
- **Query Refactoring**: Upgraded all downstream analytical queries (Phase 4, 5, 6) to query the clean production tables instead of raw staging datasets. This simplified SQL logic significantly by removing redundant type castings and empty-string filters, demonstrating a cohesive data pipeline.

*Code Reference: [03b_etl_data_load.sql](sql/03b_etl_data_load.sql)*

---

## Phase 4: Exploratory Data Analysis (EDA)
Conducted foundational SQL queries to establish the business's baseline metrics.

**Key Findings & Insights:**
- **System Scale**: 99,441 Customers, 3,095 Sellers, and 32,951 Products.
- **Total Revenue**: 15,865,727 BRL (Excluding canceled orders).
- **Average Order Value (AOV)**: ~160.56 BRL per order.
- **Seasonality & Time Span**: The dataset spans from Sept 2016 to Oct 2018. The peak sales month was **November 2017 (7,507 orders)**, strongly correlating with Black Friday campaign impacts.

*Code Reference: [04_eda.sql](sql/04_eda.sql)*

---

## Phase 5: Logistics Performance Analysis
Deep dived into the logistics performance to evaluate operational efficiency, a critical component given Brazil's expansive geography.

**Key Findings & Insights:**
- **Average Delivery Time**: Calculated via timestamp extraction (`EXTRACT(DAY)` from intervals), revealing an average delivery duration of **12.1 days**.
- **Late Delivery Rate**: Utilized subqueries and arithmetic casting to determine that **7,826 orders (8.11%)** were delivered later than the estimated date, highlighting a significant area for operational improvement.
- **Data Scrubbing**: Implemented rigorous `WHERE` conditions to filter out empty strings `''` prior to timestamp casting, preventing fatal SQL execution errors and ensuring calculation accuracy.

*Code Reference: [05_logistics_analysis.sql](sql/05_logistics_analysis.sql)*

---

## Phase 6: Customer Behavior Analysis
Analyzed purchasing patterns to evaluate customer loyalty and lifetime value.

**Key Findings & Insights:**
- **Customer Retention Crisis**: Out of ~93,000 unique customers, **90,557 (over 97%) made only a single purchase**. Olist operates primarily as a one-off acquisition channel rather than a destination for loyal, returning shoppers.
- **Top Spenders**: The highest lifetime value (LTV) customer spent **13,664.08 BRL**, which is significantly higher than the average order value (~160 BRL), indicating the presence of wholesale buyers or B2B transactions.
- **Technical Implementation**: Mastered **Common Table Expressions (CTEs)** to perform multi-level aggregations and joined 3 different tables to establish accurate financial profiles per unique individual.

*Code Reference: [06_customer_behavior.sql](sql/06_customer_behavior.sql)*

---

## Dashboard Features
- Executive KPI Overview
- Revenue Trend Analysis
- Product Category Performance
- Logistics Performance
- Delivery Analysis by State
- Customer Behavior Analysis

## Phase 7: Interactive Dashboard (Power BI)
To democratize the SQL findings, an interactive dashboard was developed in Power BI to provide executive stakeholders with a bird's-eye view of the business.
- **Data Modeling**: Connected Power BI directly to the PostgreSQL database. Built a pristine **Star Schema** with 1-to-Many bidirectional and unidirectional filter flows to correctly slice metrics by dimensions (Products, Customers).
- **DAX Measures**: Wrote advanced DAX formulas (using `CALCULATE`, `FILTER`, `SWITCH`) to accurately compute Gross Revenue, Net Revenue, Lost Revenue, and Late Delivery Rates. Handled context transition complexities (e.g., extracting Item Revenue vs Order Payments).
- **Geospatial Analytics**: Developed a geographic map utilizing DAX location string concatenation (`SWITCH` logic) to bypass native mapping errors, precisely plotting the Late Delivery Rate across all 27 Brazilian states.
- **Technical Nuance (SQL vs DAX)**: Documented and reconciled a calculation discrepancy in Average Delivery Days. PostgreSQL's `EXTRACT(DAY FROM interval)` calculates full 24-hour periods (resulting in 12.09 days), whereas Power BI's `DATEDIFF(..., DAY)` counts midnight boundary crossings (resulting in 12.50 days). Both metrics are valid within their respective contexts.
- **Visual Storytelling**: Designed a 2-page report (Executive Summary & Logistics Control Tower) utilizing Custom Themes, Scatter Charts, and Top-N Donut Charts to drive immediate business action.

### Dashboard Previews

**Page 1: Executive Summary**
![Executive Summary](reports/dashboard_page1_executive_summary.png)

**Page 2: Logistics Control Tower**
![Logistics Control Tower](reports/dashboard_page2_logistics.png)

*(The exported Power BI files (`.pbix`), PDF reports, and high-resolution images are stored in the `reports/` directory).*

---

## 📈 Strategic Business Recommendations
Based on the SQL analysis across all phases, the following strategic actions are recommended for Olist's executive team:

1. **Maximize Q4 Marketing ROI**: Given the massive spike in November 2017 (Black Friday), the marketing team should allocate the majority of the annual acquisition budget to Q4. 
2. **Strengthen Customer Retention**: The high proportion of one-time buyers (97%) suggests a massive missed opportunity. Olist should strengthen customer retention through loyalty programs (e.g., Free Shipping subscriptions), personalized promotions, and targeted remarketing campaigns.
3. **Logistics Optimization**: An 8.11% late delivery rate is detrimental to the platform's reputation. Operations must review carrier performance, especially in remote Brazilian states, and adjust the Estimated Delivery Date algorithms to set more realistic customer expectations.

---

## Future Improvements
- Customer Segmentation (RFM)
- Cohort Analysis
- Customer Lifetime Value Prediction
- Sales Forecasting
