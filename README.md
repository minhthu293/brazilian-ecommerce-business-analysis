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
