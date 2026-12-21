-- Session 8 self-study
-- Q1 SQL Server (corrected > not >=)
SELECT * FROM Orders WHERE ShippedDate > DATEADD(DAY, 5, OrderDate);
-- Q1 PostgreSQL: Seq Scan 535 rows both forms, estimate 277
SELECT * FROM orders WHERE shipped_date - order_date > 5;
SELECT * FROM orders WHERE shipped_date > order_date + 5;
-- Q2 prediction: Seq Scan + Hash Join + Seq Scan both tables — agreed
EXPLAIN (ANALYZE, BUFFERS)
SELECT c.company_name, o.order_id
FROM customers c JOIN orders o ON o.customer_id = c.customer_id;
