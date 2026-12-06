# Datax-task-four-project
# Task 4: SQL for Data Analysis

**Intern:** Ayush Baghel | **Organisation:** DataX Labs | **Tool:** Microsoft SQL Server (SSMS) - T-SQL

## Objective
Use SQL to extract and analyze data from an e-commerce database.

## Dataset
`Ecommerce_SQL_Database` with 4 tables (CSV copies in `dataset/`):
| Table | Rows | Description |
|---|---|---|
| customers | 60 | name, city, signup date, email, phone (some NULLs) |
| products | 20 | name, category, price |
| orders | 400 | customer, date, status, payment method |
| order_items | 793 | order, product, quantity, discount % (some NULLs) |

## Files
- `01_schema_and_data.sql` - creates tables and inserts data
- `02_analysis_queries.sql` - 25 queries (run after file 1)
- `Task4_Final_Report.pdf` - queries with their outputs, SSMS screenshots, key findings, interview answers
- `screenshots/` - SSMS screenshots of query output (Q5 join, Q8 and Q9 subqueries, Q12 category revenue, Q14 monthly revenue, Q18/Q19 views, Q22 after index, Q24 NULL handling)

## Concepts covered
- SELECT, WHERE, ORDER BY, GROUP BY, HAVING
- INNER, LEFT and RIGHT joins
- Subqueries (nested, correlated, IN)
- Aggregates: SUM, AVG, COUNT, MIN, MAX; ARPU calculation
- Views: `v_order_revenue`, `v_customer_summary`
- Indexes + Execution Plan / `SET STATISTICS IO` (Scan -> Seek)
- NULL handling with `IS NULL`, `COALESCE`

## How to run
1. Open SSMS and connect to your SQL Server instance
2. File > Open > `01_schema_and_data.sql`, press F5 (creates `Ecommerce_SQL_Database` and loads data)
3. Open `02_analysis_queries.sql`, select a query and press F5 to run it

## Key findings
- Revenue (excluding cancelled): about Rs.22.7 lakh from 343 orders; AOV about Rs.6,621; ARPU about Rs.42,054
- Electronics is the top category; Smartwatch is the top product
- Mumbai is the top city by revenue
- 6 customers never ordered; 2 products never sold
