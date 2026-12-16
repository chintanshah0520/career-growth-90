-- Session 4 practical queries
-- PostgreSQL: Neon SQL Editor / pgAdmin (lowercase underscore names)
-- SQL Server: SSMS, localhost, database Northwind

-- ============================================================
-- pg_stat_statements
-- Local PostgreSQL result: ERROR pg_stat_statements must be loaded via
-- "shared_preload_libraries" (SQL state 55000);
-- SHOW shared_preload_libraries returned empty.
-- Fix (needs laptop owner's permission): set in postgresql.conf
--   shared_preload_libraries = 'pg_stat_statements'
-- then restart the postgresql-x64-19 service.
-- On Neon the extension already exists, so this part ran on Neon.
-- ============================================================
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;

-- Northwind workload queries
SELECT customer_id, COUNT(*) AS order_count FROM orders
GROUP BY customer_id ORDER BY order_count DESC;
-- pg_stat_statements: 1 call, mean 1.88 ms, 89 rows

SELECT order_id, order_date, freight FROM orders
WHERE ship_country = 'Germany' ORDER BY order_date DESC;

SELECT c.company_name, COUNT(*) AS order_count
FROM customers c JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.company_name ORDER BY order_count DESC;
-- pg_stat_statements: 1 call, mean 1.67 ms, 89 rows

-- Read the view (top row was CREATE EXTENSION itself, 161.7 ms;
-- tool catalog queries follow; literals normalized to $1, $2)
SELECT query, calls, total_exec_time, mean_exec_time, rows
FROM pg_stat_statements ORDER BY total_exec_time DESC LIMIT 10;

-- ============================================================
-- Pagila varied queries (database Pagila, film = 1,000)
-- ============================================================
-- join: 3 calls, mean 24.7 ms
SELECT f.title, COUNT(*) AS rentals
FROM rental r
JOIN inventory i ON i.inventory_id = r.inventory_id
JOIN film f ON f.film_id = i.film_id
GROUP BY f.title ORDER BY rentals DESC LIMIT 10;

-- group-by: TOP workload query — 3 calls, total 656.9 ms, mean 219 ms
-- (big table, cold first run)
SELECT customer_id, SUM(amount) AS total_paid FROM payment
GROUP BY customer_id ORDER BY total_paid DESC LIMIT 10;

-- date filter
SELECT payment_id, customer_id, amount, payment_date FROM payment
WHERE payment_date >= '2007-02-01' AND payment_date < '2007-03-01'
ORDER BY payment_date;

-- subquery: mean 1.29 ms
SELECT title, rental_rate FROM film
WHERE rental_rate > (SELECT AVG(rental_rate) FROM film)
ORDER BY rental_rate DESC LIMIT 10;

-- filter + sort: mean 1.14 ms
SELECT film_id, title, replacement_cost FROM film
WHERE replacement_cost > 25 ORDER BY replacement_cost DESC LIMIT 10;

-- Same view check afterwards
SELECT query, calls, total_exec_time, mean_exec_time, rows
FROM pg_stat_statements ORDER BY total_exec_time DESC LIMIT 10;

-- ============================================================
-- Covering-index drill — SQL Server (Ctrl+M)
-- Before: Index Scan. After: Index Seek, no lookup.
-- ============================================================
SELECT OrderDate, CustomerID, Freight FROM dbo.Orders
WHERE OrderDate >= '1997-01-01' AND OrderDate < '1998-01-01';

CREATE NONCLUSTERED INDEX IX_Orders_OrderDate_CoverPractice
ON dbo.Orders(OrderDate) INCLUDE (CustomerID, Freight);

SELECT OrderDate, CustomerID, Freight FROM dbo.Orders
WHERE OrderDate >= '1997-01-01' AND OrderDate < '1998-01-01';

DROP INDEX IX_Orders_OrderDate_CoverPractice ON dbo.Orders;

-- ============================================================
-- Covering-index drill — PostgreSQL
-- Before: Seq Scan. After: Index Scan.
-- ============================================================
EXPLAIN ANALYZE
SELECT order_date, customer_id, freight FROM orders
WHERE order_date >= '1997-01-01' AND order_date < '1998-01-01';

CREATE INDEX idx_orders_order_date_cover_practice
ON orders(order_date) INCLUDE (customer_id, freight);

EXPLAIN ANALYZE
SELECT order_date, customer_id, freight FROM orders
WHERE order_date >= '1997-01-01' AND order_date < '1998-01-01';

DROP INDEX idx_orders_order_date_cover_practice;
