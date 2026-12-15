# Amazon Fresh — End-to-End SQL Data Analysis

An end-to-end relational database design and SQL data analysis project built in **MySQL Workbench** using the Amazon Fresh retail dataset (`customers`, `suppliers`, `products`, `orders`, `order_details`, and `reviews`).

## Database Schema (EER Diagram)
<img width="786" height="733" alt="amazon_fresh_eer" src="https://github.com/user-attachments/assets/08b97b53-65a4-45e6-b3eb-7b864d7f8f0c" />


## Project Scope & SQL Techniques
- **Schema Design & Constraints:** Configured primary keys, foreign key relationships, `CHECK` constraints (`Rating` 1–5, `Age > 18`), `UNIQUE`, `NOT NULL`, and `DEFAULT` constraints.
- **3NF Database Normalization:** Eliminated transitive dependencies in `products` by extracting 24 unique `(Category, SubCategory)` pairs into a `product_categories` lookup table linked via `CategoryID`.
- **DML & Querying:** Executed `INSERT`, `UPDATE`, and `DELETE` operations alongside multi-table `JOIN`s, `GROUP BY`/`HAVING` aggregations, `DENSE_RANK()` window functions, and nested subqueries.

## Key Business Insights
- **High-Value Customers:** Identified **956 high-value customers** spending over ₹5,000, led by top spender Hannah Day (₹69,698), and flagged **11 inactive customers** with zero orders for targeted re-engagement.
- **Revenue & Product Performance:** Ranked top revenue-generating products—led by **Capital Snack** (₹1,09,143), **Society Vegetable** (₹1,01,997), and **Fish Dair** (₹99,132)—alongside 26 top-rated items averaging above 4.0 stars.
- **Supply Chain & Order Trends:** Identified **Riley LLC** as the largest stock supplier (1,878 units across 5 products) and analyzed city-level Prime membership concentration and bulk orders (>10 units).

## Repository Contents
- `amazon_fresh_project.sql` — Complete SQL script covering Tasks 1–14 (DDL, DML, Constraints, Joins, Window Functions, 3NF Normalization, Subqueries, and Business Insights).
- `amazon_fresh_eer.png` — Entity-Relationship diagram of the normalized `amazon_fresh` schema.
- `amazon_fresh_eer.mwb` — MySQL Workbench model file.

## Tools Used
- **MySQL 8.0** & **MySQL Workbench**
