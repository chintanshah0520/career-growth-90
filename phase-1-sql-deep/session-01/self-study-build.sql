-- Session 1 — Self-study build (written from blank, notes closed)
-- ============================================================
-- Q1 (SQL Server): OrderID, OrderDate, ShipCountry for orders shipped
-- to Germany, newest first.
-- My prediction before running: Table Scan.
-- Actual: Clustered Index Scan + Sort, 122 rows.
-- Verdict: query correct; prediction right in meaning (whole table read) —
-- the name differs because Orders' data lives in its clustered index.
-- ============================================================
SELECT OrderID, OrderDate, ShipCountry
FROM Orders
WHERE ShipCountry = 'Germany'
ORDER BY OrderDate DESC;

-- ============================================================
-- Q2 (PostgreSQL): each customer in London — company name + order count.
-- My prediction before running: 2 Seq Scans + grouping.
-- Actual: Seq Scan customers (filter city) -> Hash -> Seq Scan orders
--         -> Hash Join (46 rows) -> HashAggregate (6 rows). 0.345 ms.
-- ============================================================

-- FIRST ATTEMPT (bug — kept for learning): London is a city, not a country.
-- This ran with no error but returned 0 rows.
SELECT c.company_name, COUNT(o.order_id) AS "Total Orders"
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.ship_country = 'London'
GROUP BY c.company_name;

-- CORRECTED QUERY (filter on the customer's city):
SELECT c.company_name, COUNT(o.order_id) AS "Total Orders"
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE c.city = 'London'
GROUP BY c.company_name;

-- The corrected query as I ran it for the plan:
EXPLAIN ANALYZE
SELECT c.company_name, COUNT(o.order_id) AS "Total Orders"
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE c.city = 'London'
GROUP BY c.company_name;
