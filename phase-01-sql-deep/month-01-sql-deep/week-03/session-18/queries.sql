-- Session 18 (Fri 25 Dec 2026) — Index Maintenance + Query Anti-Patterns
-- Started Sat 26 Dec 2026.

/* ============================================================
   Practical 1 — Five anti-pattern pairs, SQL Server Northwind
   SSMS, database Northwind, Ctrl+M.
   ============================================================ */

USE Northwind;
GO

-- 1. Function on column: bad, then fixed.
SELECT OrderID, OrderDate
FROM dbo.Orders
WHERE YEAR(OrderDate) = 1997;

SELECT OrderID, OrderDate
FROM dbo.Orders
WHERE OrderDate >= '1997-01-01'
  AND OrderDate < '1998-01-01';

-- 2. SELECT *: bad, then fixed named columns.
SELECT *
FROM dbo.Orders
WHERE CustomerID = 'ALFKI';

SELECT OrderID, OrderDate, Freight
FROM dbo.Orders
WHERE CustomerID = 'ALFKI';

-- 3. NOT IN with NULLs: bad, then fixed NOT EXISTS.
SELECT OrderID, ShipRegion
FROM dbo.Orders
WHERE ShipRegion NOT IN (SELECT Region FROM dbo.Employees);

SELECT o.OrderID, o.ShipRegion
FROM dbo.Orders o
WHERE o.ShipRegion IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM dbo.Employees e
      WHERE e.Region = o.ShipRegion
  );

-- 4. Implicit conversion check.
SELECT OrderID, CustomerID
FROM dbo.Orders
WHERE CustomerID = N'ALFKI';

SELECT OrderID, CustomerID
FROM dbo.Orders
WHERE CustomerID = 'ALFKI';

-- 5. Leading-wildcard LIKE: bad, then prefix form.
SELECT ProductName
FROM dbo.Products
WHERE ProductName LIKE '%chai%';

SELECT ProductName
FROM dbo.Products
WHERE ProductName LIKE 'chai%';

/* ============================================================
   Practical 2 — Same five pairs, PostgreSQL Northwind
   pgAdmin/Neon, database Northwind.
   ============================================================ */

-- 1. Function on column: bad, then fixed.
EXPLAIN ANALYZE
SELECT order_id, order_date
FROM orders
WHERE EXTRACT(YEAR FROM order_date) = 1997;

EXPLAIN ANALYZE
SELECT order_id, order_date
FROM orders
WHERE order_date >= '1997-01-01'
  AND order_date < '1998-01-01';

-- 2. SELECT *: bad, then fixed named columns.
EXPLAIN ANALYZE
SELECT *
FROM orders
WHERE customer_id = 'ALFKI';

EXPLAIN ANALYZE
SELECT order_id, order_date, freight
FROM orders
WHERE customer_id = 'ALFKI';

-- 3. NOT IN with NULLs: bad, then fixed NOT EXISTS.
EXPLAIN ANALYZE
SELECT order_id, ship_region
FROM orders
WHERE ship_region NOT IN (SELECT region FROM employees);

EXPLAIN ANALYZE
SELECT o.order_id, o.ship_region
FROM orders o
WHERE o.ship_region IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM employees e
      WHERE e.region = o.ship_region
  );

-- 4. Type conversion check.
EXPLAIN ANALYZE
SELECT order_id, customer_id
FROM orders
WHERE order_id = '10248';

-- 5. Leading-wildcard LIKE: bad, then prefix form as first run.
EXPLAIN ANALYZE
SELECT product_name
FROM products
WHERE product_name LIKE '%chai%';

EXPLAIN ANALYZE
SELECT product_name
FROM products
WHERE product_name LIKE 'chai%';

-- Correct-case rerun: PostgreSQL LIKE is case-sensitive; product is Chai.
-- Result: Seq Scan, actual 1 row, 76 removed by filter, execution 0.122 ms.
EXPLAIN ANALYZE
SELECT product_name
FROM products
WHERE product_name LIKE 'Chai%';

/* ============================================================
   Practical 3 — Index maintenance, SQL Server Northwind
   ============================================================ */

USE Northwind;
GO

-- List Orders indexes with whole definitions.
SELECT i.name, i.type_desc, i.is_unique, c.name AS column_name,
       ic.key_ordinal, ic.is_included_column
FROM sys.indexes i
JOIN sys.index_columns ic
  ON i.object_id = ic.object_id
 AND i.index_id = ic.index_id
JOIN sys.columns c
  ON ic.object_id = c.object_id
 AND ic.column_id = c.column_id
WHERE i.object_id = OBJECT_ID('dbo.Orders')
ORDER BY i.name, ic.key_ordinal, ic.index_column_id;

-- Check fragmentation with clear column names.
SELECT
    i.name AS index_name,
    ps.avg_fragmentation_in_percent AS fragmentation_percent,
    ps.page_count AS pages
FROM sys.dm_db_index_physical_stats(
    DB_ID('Northwind'),
    OBJECT_ID('dbo.Orders'),
    NULL, NULL, 'LIMITED'
) ps
JOIN sys.indexes i
  ON i.object_id = ps.object_id
 AND i.index_id = ps.index_id
WHERE i.name = 'IX_Orders_CustomerID';

-- Reorganize known index.
ALTER INDEX IX_Orders_CustomerID ON dbo.Orders REORGANIZE;

-- Re-check fragmentation.
SELECT
    i.name AS index_name,
    ps.avg_fragmentation_in_percent AS fragmentation_percent,
    ps.page_count AS pages
FROM sys.dm_db_index_physical_stats(
    DB_ID('Northwind'),
    OBJECT_ID('dbo.Orders'),
    NULL, NULL, 'LIMITED'
) ps
JOIN sys.indexes i
  ON i.object_id = ps.object_id
 AND i.index_id = ps.index_id
WHERE i.name = 'IX_Orders_CustomerID';

/* ============================================================
   Practical 4 — Index maintenance, PostgreSQL Northwind
   ============================================================ */

CREATE INDEX idx_orders_order_date_maint_practice
ON orders(order_date);

SELECT indexrelname,
       pg_size_pretty(pg_relation_size(indexrelid)) AS index_size
FROM pg_stat_user_indexes
WHERE relname = 'orders'
ORDER BY pg_relation_size(indexrelid) DESC;

REINDEX INDEX idx_orders_order_date_maint_practice;

SELECT indexrelname,
       pg_size_pretty(pg_relation_size(indexrelid)) AS index_size
FROM pg_stat_user_indexes
WHERE relname = 'orders'
ORDER BY pg_relation_size(indexrelid) DESC;

DROP INDEX idx_orders_order_date_maint_practice;

/* ============================================================
   Practical 5 — Big table, AdventureWorks
   Do not rebuild.
   ============================================================ */

USE AdventureWorks;
GO

SELECT
    i.name AS index_name,
    ps.avg_fragmentation_in_percent AS fragmentation_percent,
    ps.page_count AS pages
FROM sys.dm_db_index_physical_stats(
    DB_ID('AdventureWorks'),
    OBJECT_ID('Sales.SalesOrderHeader'),
    NULL, NULL, 'LIMITED'
) ps
JOIN sys.indexes i
  ON i.object_id = ps.object_id
 AND i.index_id = ps.index_id
ORDER BY ps.page_count DESC;

/* ============================================================
   Practical 6 — Big table, Bookings
   pgAdmin, database Bookings. Do not reindex.
   ============================================================ */

SELECT schemaname, relname, indexrelname,
       pg_size_pretty(pg_relation_size(indexrelid)) AS index_size
FROM pg_stat_user_indexes
WHERE schemaname = 'bookings'
ORDER BY pg_relation_size(indexrelid) DESC
LIMIT 10;

SELECT relname,
       pg_size_pretty(pg_total_relation_size(relid)) AS total_size
FROM pg_stat_user_tables
WHERE schemaname = 'bookings'
ORDER BY pg_total_relation_size(relid) DESC
LIMIT 10;

-- Rebuild form to know from the largest index found; do not run today:
-- REINDEX INDEX bookings.ticket_flights_pkey;
