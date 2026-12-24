-- Session 5 queries — When NOT to index + statistics and stale plans
-- Worked Wed 16 Dec 2026

-- ============================================================
-- SQL Server (SSMS, database Northwind, Ctrl+M for plans)
-- ============================================================

-- Duplicate indexes
CREATE NONCLUSTERED INDEX IX_Orders_OrderDate_PracticeA ON dbo.Orders(OrderDate);
CREATE NONCLUSTERED INDEX IX_Orders_OrderDate_PracticeB ON dbo.Orders(OrderDate, CustomerID);

-- Plan used PracticeB
SELECT OrderID, OrderDate, CustomerID FROM dbo.Orders
WHERE OrderDate >= '1997-01-01' AND OrderDate < '1998-01-01';

-- Write cost try 1: Freight not in indexes -> 678 rows, logical reads 20 with and without
SELECT * INTO dbo.OrdersWritePractice FROM dbo.Orders;
CREATE NONCLUSTERED INDEX IX_WritePractice_A ON dbo.OrdersWritePractice(OrderDate);
CREATE NONCLUSTERED INDEX IX_WritePractice_B ON dbo.OrdersWritePractice(OrderDate, CustomerID);
SET STATISTICS IO ON;
UPDATE dbo.OrdersWritePractice SET Freight = Freight + 0.01
WHERE OrderDate >= '1997-01-01';
SET STATISTICS IO OFF;
DROP TABLE dbo.OrdersWritePractice;

SELECT * INTO dbo.OrdersWritePractice2 FROM dbo.Orders;
SET STATISTICS IO ON;
UPDATE dbo.OrdersWritePractice2 SET Freight = Freight + 0.01
WHERE OrderDate >= '1997-01-01';
SET STATISTICS IO OFF;
DROP TABLE dbo.OrdersWritePractice2;

-- Write cost corrected: update indexed column OrderDate
-- With both indexes: more than 5,000 logical reads
SELECT * INTO dbo.OrdersWritePractice FROM dbo.Orders;
CREATE NONCLUSTERED INDEX IX_WritePractice_A ON dbo.OrdersWritePractice(OrderDate);
CREATE NONCLUSTERED INDEX IX_WritePractice_B ON dbo.OrdersWritePractice(OrderDate, CustomerID);
SET STATISTICS IO ON;
UPDATE dbo.OrdersWritePractice SET OrderDate = DATEADD(day, 1, OrderDate)
WHERE OrderDate >= '1997-01-01';
SET STATISTICS IO OFF;
DROP TABLE dbo.OrdersWritePractice;

-- Without indexes: 20 logical reads
SELECT * INTO dbo.OrdersWritePractice2 FROM dbo.Orders;
SET STATISTICS IO ON;
UPDATE dbo.OrdersWritePractice2 SET OrderDate = DATEADD(day, 1, OrderDate)
WHERE OrderDate >= '1997-01-01';
SET STATISTICS IO OFF;
DROP TABLE dbo.OrdersWritePractice2;

-- Drop duplicates from real table
DROP INDEX IX_Orders_OrderDate_PracticeA ON dbo.Orders;
DROP INDEX IX_Orders_OrderDate_PracticeB ON dbo.Orders;

-- Statistics: stale estimate 122 vs actual 199, after refresh + recompile 199 = 199
SELECT * INTO dbo.OrdersStatsPractice FROM dbo.Orders;

SELECT OrderID, OrderDate, ShipCountry FROM dbo.OrdersStatsPractice
WHERE ShipCountry = 'Germany';

UPDATE dbo.OrdersStatsPractice SET ShipCountry = 'Germany'
WHERE ShipCountry = 'France';   -- 77 rows affected

SELECT OrderID, OrderDate, ShipCountry FROM dbo.OrdersStatsPractice
WHERE ShipCountry = 'Germany';   -- estimated 122, actual 199 (stale)

UPDATE STATISTICS dbo.OrdersStatsPractice;

SELECT OrderID, OrderDate, ShipCountry FROM dbo.OrdersStatsPractice
WHERE ShipCountry = 'Germany'
OPTION (RECOMPILE);              -- estimated 199, actual 199

DROP TABLE dbo.OrdersStatsPractice;

-- See statistics on real table
SELECT s.name AS statistic_name, s.auto_created, s.user_created,
       STATS_DATE(s.object_id, s.stats_id) AS last_updated
FROM sys.stats AS s
WHERE s.object_id = OBJECT_ID('dbo.Orders');

DBCC SHOW_STATISTICS ('dbo.Orders', 'OrderDate');

-- Real table refresh; 1997 estimate already correct (408 = 408)
UPDATE STATISTICS dbo.Orders;

SELECT OrderID, OrderDate, CustomerID FROM dbo.Orders
WHERE OrderDate >= '1997-01-01' AND OrderDate < '1998-01-01';

-- ============================================================
-- PostgreSQL (database Northwind)
-- ============================================================

-- Duplicate indexes
CREATE INDEX idx_orders_order_date_practice_a ON orders(order_date);
CREATE INDEX idx_orders_order_date_practice_b ON orders(order_date, customer_id);

EXPLAIN ANALYZE
SELECT order_id, order_date, customer_id FROM orders
WHERE order_date >= '1997-01-01' AND order_date < '1998-01-01';

DROP INDEX idx_orders_order_date_practice_a;
DROP INDEX idx_orders_order_date_practice_b;

-- Write cost: updating indexed order_date, 678 rows
-- With both indexes: Buffers shared hit=4753 dirtied=26, 16.279 ms
CREATE TABLE orders_write_practice AS SELECT * FROM orders;
CREATE INDEX idx_write_practice_a ON orders_write_practice(order_date);
CREATE INDEX idx_write_practice_b ON orders_write_practice(order_date, customer_id);
EXPLAIN (ANALYZE, BUFFERS)
UPDATE orders_write_practice SET order_date = order_date + INTERVAL '1 day'
WHERE order_date >= '1997-01-01';
DROP TABLE orders_write_practice;

-- Without indexes: Buffers shared hit=2038 dirtied=12, 11.967 ms
CREATE TABLE orders_write_practice2 AS SELECT * FROM orders;
EXPLAIN (ANALYZE, BUFFERS)
UPDATE orders_write_practice2 SET order_date = order_date + INTERVAL '1 day'
WHERE order_date >= '1997-01-01';
DROP TABLE orders_write_practice2;

-- Statistics: estimated 1 -> 130 -> 199, actual 122 -> 199 -> 199
CREATE TABLE orders_stats_practice AS SELECT * FROM orders;

EXPLAIN ANALYZE
SELECT * FROM orders_stats_practice WHERE ship_country = 'Germany';

UPDATE orders_stats_practice SET ship_country = 'Germany'
WHERE ship_country = 'France';   -- 77 rows

EXPLAIN ANALYZE
SELECT * FROM orders_stats_practice WHERE ship_country = 'Germany';

ANALYZE orders_stats_practice;

EXPLAIN ANALYZE
SELECT * FROM orders_stats_practice WHERE ship_country = 'Germany';

DROP TABLE orders_stats_practice;
