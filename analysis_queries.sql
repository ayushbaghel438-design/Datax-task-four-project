-- =====================================================
-- Task 4: SQL for Data Analysis  |  Part 2: Analysis Queries (T-SQL / SSMS)
-- Run 01_schema_and_data.sql first, then run each query (select it and press F5).
-- =====================================================
USE Ecommerce_SQL_Database;
GO

-- ##### A. SELECT, WHERE, ORDER BY, GROUP BY #####

-- Q1: Customers from Gwalior, newest signup first
-- Note: WHERE filters rows, ORDER BY sorts them.
SELECT customer_id, name, city, signup_date
FROM customers
WHERE city = 'Gwalior'
ORDER BY signup_date DESC;

-- Q2: Products costing more than Rs.1500 (high to low)
SELECT product_name, category, price
FROM products
WHERE price > 1500
ORDER BY price DESC;

-- Q3: Number of orders by status
-- Note: GROUP BY collapses rows into one row per status.
SELECT status, COUNT(*) AS total_orders
FROM orders
GROUP BY status
ORDER BY total_orders DESC;

-- Q4: Payment methods with more than 95 orders (HAVING)
-- Note: HAVING filters groups after aggregation (WHERE cannot do this).
SELECT payment_method, COUNT(*) AS total_orders
FROM orders
GROUP BY payment_method
HAVING COUNT(*) > 95
ORDER BY total_orders DESC;

-- ##### B. JOINS (INNER, LEFT, RIGHT) #####

-- Q5: INNER JOIN - order details with customer and product (first 10)
-- Note: INNER JOIN returns only rows that match in both tables.
SELECT TOP 10 o.order_id, c.name AS customer, p.product_name, oi.quantity,
       ROUND(p.price * oi.quantity, 2) AS gross_amount
FROM orders o
INNER JOIN customers   c  ON o.customer_id = c.customer_id
INNER JOIN order_items oi ON o.order_id    = oi.order_id
INNER JOIN products    p  ON oi.product_id = p.product_id
ORDER BY o.order_id;

-- Q6: LEFT JOIN - customers who never placed an order
-- Note: LEFT JOIN keeps every customer; unmatched orders show NULL.
SELECT c.customer_id, c.name, c.city, o.order_id
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- Q7: RIGHT JOIN - products that were never sold
-- Note: RIGHT JOIN keeps every product.
SELECT p.product_id, p.product_name, p.category, oi.item_id
FROM order_items oi
RIGHT JOIN products p ON oi.product_id = p.product_id
WHERE oi.item_id IS NULL;

-- ##### C. SUBQUERIES #####

-- Q8: Customers who spent more than the average customer (subquery in HAVING)
-- Note: Nested subquery computes average spend per customer; outer query compares each customer to it.
SELECT TOP 10 c.name, ROUND(SUM(p.price * oi.quantity * (1 - COALESCE(oi.discount_pct,0)/100.0)),2) AS total_spent
FROM customers c
JOIN orders o       ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products p     ON oi.product_id = p.product_id
WHERE o.status <> 'Cancelled'
GROUP BY c.customer_id, c.name
HAVING SUM(p.price * oi.quantity * (1 - COALESCE(oi.discount_pct,0)/100.0)) > (
    SELECT AVG(cust_total) FROM (
        SELECT SUM(p.price * oi.quantity * (1 - COALESCE(oi.discount_pct,0)/100.0)) AS cust_total
        FROM orders o2
        JOIN order_items oi ON o2.order_id = oi.order_id
        JOIN products p     ON oi.product_id = p.product_id
        WHERE o2.status <> 'Cancelled'
        GROUP BY o2.customer_id) AS cust_totals)
ORDER BY total_spent DESC;

-- Q9: Products priced above their own category average (correlated subquery)
-- Note: Correlated subquery re-runs for every outer row.
SELECT p.product_name, p.category, p.price
FROM products p
WHERE p.price > (SELECT AVG(price) FROM products WHERE category = p.category)
ORDER BY p.category, p.price DESC;

-- Q10: Customers who have bought from the Electronics category (IN subquery)
SELECT TOP 10 customer_id, name, city
FROM customers
WHERE customer_id IN (
    SELECT o.customer_id
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p     ON oi.product_id = p.product_id
    WHERE p.category = 'Electronics')
ORDER BY name;

-- ##### D. AGGREGATE FUNCTIONS (SUM, AVG, COUNT, MIN, MAX) #####

-- Q11: Business KPIs - revenue, orders, AOV and ARPU (excluding cancelled)
-- Note: ARPU = total revenue / number of unique paying users.
SELECT ROUND(SUM(p.price * oi.quantity * (1 - COALESCE(oi.discount_pct,0)/100.0)),2)                                   AS total_revenue,
       COUNT(DISTINCT o.order_id)                            AS total_orders,
       COUNT(DISTINCT o.customer_id)                         AS active_customers,
       ROUND(SUM(p.price * oi.quantity * (1 - COALESCE(oi.discount_pct,0)/100.0))/COUNT(DISTINCT o.order_id),2)        AS avg_order_value,
       ROUND(SUM(p.price * oi.quantity * (1 - COALESCE(oi.discount_pct,0)/100.0))/COUNT(DISTINCT o.customer_id),2)     AS avg_revenue_per_user
FROM orders o
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products p     ON oi.product_id = p.product_id
WHERE o.status <> 'Cancelled';

-- Q12: Revenue by product category
SELECT p.category,
       SUM(oi.quantity)            AS units_sold,
       ROUND(SUM(p.price * oi.quantity * (1 - COALESCE(oi.discount_pct,0)/100.0)),2)         AS revenue,
       ROUND(AVG(p.price),2)       AS avg_price
FROM order_items oi
JOIN orders o   ON oi.order_id   = o.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.status <> 'Cancelled'
GROUP BY p.category
ORDER BY revenue DESC;

-- Q13: Top 5 products by revenue
SELECT TOP 5 p.product_name, p.category,
       SUM(oi.quantity)    AS units_sold,
       ROUND(SUM(p.price * oi.quantity * (1 - COALESCE(oi.discount_pct,0)/100.0)),2) AS revenue
FROM order_items oi
JOIN orders o   ON oi.order_id   = o.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.status <> 'Cancelled'
GROUP BY p.product_id, p.product_name, p.category
ORDER BY revenue DESC;

-- Q14: Monthly revenue for 2025
-- Note: FORMAT() turns the date into a 'yyyy-MM' month label.
SELECT FORMAT(o.order_date, 'yyyy-MM') AS month,
       COUNT(DISTINCT o.order_id)      AS orders,
       ROUND(SUM(p.price * oi.quantity * (1 - COALESCE(oi.discount_pct,0)/100.0)),2)             AS revenue
FROM orders o
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products p     ON oi.product_id = p.product_id
WHERE o.status <> 'Cancelled'
  AND o.order_date BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY FORMAT(o.order_date, 'yyyy-MM')
ORDER BY month;

-- Q15: City-wise revenue and customers
SELECT c.city,
       COUNT(DISTINCT c.customer_id) AS customers,
       ROUND(SUM(p.price * oi.quantity * (1 - COALESCE(oi.discount_pct,0)/100.0)),2)           AS revenue
FROM customers c
JOIN orders o       ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products p     ON oi.product_id = p.product_id
WHERE o.status <> 'Cancelled'
GROUP BY c.city
ORDER BY revenue DESC;

-- ##### E. VIEWS FOR ANALYSIS #####

-- Q16: Create view: order-level revenue
-- Note: A view is a saved query that behaves like a virtual table.
DROP VIEW IF EXISTS v_order_revenue;
GO
CREATE VIEW v_order_revenue AS
SELECT o.order_id, o.customer_id, o.order_date, o.status,
       ROUND(SUM(p.price * oi.quantity * (1 - COALESCE(oi.discount_pct,0)/100.0)),2) AS order_total
FROM orders o
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products p     ON oi.product_id = p.product_id
GROUP BY o.order_id, o.customer_id, o.order_date, o.status;
GO

-- Q17: Create view: customer summary
DROP VIEW IF EXISTS v_customer_summary;
GO
CREATE VIEW v_customer_summary AS
SELECT c.customer_id, c.name, c.city,
       COUNT(v.order_id)                 AS orders_placed,
       ROUND(COALESCE(SUM(v.order_total),0),2) AS lifetime_value
FROM customers c
LEFT JOIN v_order_revenue v
       ON c.customer_id = v.customer_id AND v.status <> 'Cancelled'
GROUP BY c.customer_id, c.name, c.city;
GO

-- Q18: Use the view: Top 5 customers by lifetime value
-- Note: Once the view exists the complex joins are hidden behind one simple SELECT.
SELECT TOP 5 * FROM v_customer_summary
ORDER BY lifetime_value DESC;

-- Q19: Use the view: Average revenue per user by city
-- Note: Includes customers with zero orders, so ARPU here = revenue per registered user.
SELECT city,
       COUNT(*) AS customers,
       ROUND(AVG(lifetime_value),2) AS arpu
FROM v_customer_summary
GROUP BY city
ORDER BY arpu DESC;

-- ##### F. OPTIMIZATION WITH INDEXES #####

-- Q20: BEFORE index - query plan for fetching one customer's orders
-- Note: Take a screenshot of the Execution Plan tab and the Messages tab (logical reads) before and after the index.
SET STATISTICS IO ON;   -- shows logical reads in the Messages tab
-- Also press Ctrl+L to see the Estimated Execution Plan
SELECT order_id, customer_id FROM orders WHERE customer_id = 10;

-- Q21: Create indexes on join/filter columns
DROP INDEX IF EXISTS idx_orders_customer ON orders;
DROP INDEX IF EXISTS idx_orders_date     ON orders;
DROP INDEX IF EXISTS idx_items_order     ON order_items;
DROP INDEX IF EXISTS idx_items_product   ON order_items;
GO
CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_orders_date     ON orders(order_date);
CREATE INDEX idx_items_order     ON order_items(order_id);
CREATE INDEX idx_items_product   ON order_items(product_id);
GO

-- Q22: AFTER index - same query plan
-- Note: Take a screenshot of the Execution Plan tab and the Messages tab (logical reads) before and after the index.
SET STATISTICS IO ON;   -- shows logical reads in the Messages tab
-- Also press Ctrl+L to see the Estimated Execution Plan
SELECT order_id, customer_id FROM orders WHERE customer_id = 10;

-- ##### G. HANDLING NULL VALUES #####

-- Q23: Count missing values in customers
-- Note: Use IS NULL, never = NULL.
SELECT COUNT(*)                                        AS total_customers,
       SUM(CASE WHEN email IS NULL THEN 1 ELSE 0 END)  AS missing_email,
       SUM(CASE WHEN phone IS NULL THEN 1 ELSE 0 END)  AS missing_phone
FROM customers;

-- Q24: Replace NULLs using COALESCE
SELECT TOP 8 customer_id, name,
       COALESCE(email, 'not provided') AS email,
       COALESCE(phone, 'not provided') AS phone
FROM customers
WHERE email IS NULL OR phone IS NULL;

-- Q25: AVG ignores NULL - compare with treating NULL as 0
-- Note: Choose deliberately: NULL means 'unknown', 0 means 'no discount'.
SELECT ROUND(AVG(discount_pct),2)               AS avg_ignoring_null,
       ROUND(AVG(COALESCE(discount_pct,0)),2)   AS avg_null_as_zero
FROM order_items;
