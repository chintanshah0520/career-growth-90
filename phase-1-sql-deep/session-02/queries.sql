-- Session 2 practical queries
-- SQL Server: SSMS, localhost, database Northwind
-- PostgreSQL: pgAdmin/DBeaver or Neon, database Northwind (lowercase underscore names)

-- ============================================================
-- SQL Server: check existing indexes on Orders first
-- (the Northwind install script already created an OrderDate index)
-- ============================================================
SELECT name, type_desc FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.Orders');

-- Drop it just for the experiment (only if listed above)
DROP INDEX OrderDate ON dbo.Orders;

-- Before: predict scan or seek, run with Ctrl+M, note the scan
SELECT OrderID, OrderDate
FROM Orders
WHERE OrderDate >= '1997-01-01' AND OrderDate < '1998-01-01';

-- Create the index (puts it back)
CREATE INDEX OrderDate ON Orders(OrderDate);

-- After: same query, Ctrl+M, note the change
SELECT OrderID, OrderDate
FROM Orders
WHERE OrderDate >= '1997-01-01' AND OrderDate < '1998-01-01';

-- ============================================================
-- PostgreSQL: check existing indexes on orders
-- (only orders_pkey expected — no order_date index, nothing to drop)
-- ============================================================
SELECT indexname, indexdef FROM pg_indexes WHERE tablename = 'orders';

-- Before: Seq Scan, cost 0.00..26.45, rows est 409 / actual 408,
-- Rows Removed by Filter 422, Buffers shared hit=14, Execution 0.268 ms
EXPLAIN ANALYZE
SELECT order_id, order_date
FROM orders
WHERE order_date >= '1997-01-01' AND order_date < '1998-01-01';

-- Create the index
CREATE INDEX idx_orders_order_date ON orders (order_date);

-- After: Seq Scan AGAIN — 408 of 830 rows match (49% of the table),
-- so the planner kept the scan; the index exists but using it costs more
EXPLAIN ANALYZE
SELECT order_id, order_date
FROM orders
WHERE order_date >= '1997-01-01' AND order_date < '1998-01-01';

-- See the index actually used: narrow range (one month, ~30-40 rows)
EXPLAIN ANALYZE
SELECT order_id, order_date
FROM orders
WHERE order_date >= '1997-06-01' AND order_date < '1997-07-01';

-- Force it once for learning only (never a real setting):
-- the forced index plan costs MORE than the Seq Scan's 26.45
SET enable_seqscan = off;
EXPLAIN ANALYZE
SELECT order_id, order_date
FROM orders
WHERE order_date >= '1997-01-01' AND order_date < '1998-01-01';
SET enable_seqscan = on;
