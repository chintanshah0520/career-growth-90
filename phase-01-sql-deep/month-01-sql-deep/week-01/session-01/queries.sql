-- Session 1 — Practical queries (execution plans in both engines, Northwind)
-- ============================================================
-- SQL SERVER (SSMS with Ctrl+M, or db<>fiddle -> SQL Server)
-- ============================================================

-- Practical query. Prediction before running: seek (Orders has an index on CustomerID).
SELECT * FROM Orders WHERE CustomerID = 'ALFKI';

-- Break it: function on the filter column. Re-run and compare the plan, then fix it back.
SELECT * FROM Orders WHERE UPPER(CustomerID) = 'ALFKI';

-- Extra check from my questions: filter ON the indexed column (OrderDate).
-- This one uses an Index Seek on the OrderDate index.
SELECT OrderID, OrderDate FROM Orders WHERE OrderDate >= '1998-01-01';

-- Extra check from my questions: only columns that live inside the OrderDate
-- index (OrderDate + OrderID). The plan reads the index in order, so the
-- Sort operator disappears.
SELECT OrderID, OrderDate FROM Orders ORDER BY OrderDate DESC;

-- ============================================================
-- POSTGRESQL (pgAdmin / Neon, or db<>fiddle -> PostgreSQL)
-- NOTE: underscore names and lowercase tables in this version of Northwind.
-- ============================================================

-- Practical query, plan only, then plan + real run.
EXPLAIN SELECT * FROM orders WHERE customer_id = 'ALFKI';
EXPLAIN ANALYZE SELECT * FROM orders WHERE customer_id = 'ALFKI';

-- Break it: function on the filter column. Re-run and compare the plan, then fix it back.
EXPLAIN ANALYZE SELECT * FROM orders WHERE UPPER(customer_id) = 'ALFKI';

-- Check which indexes exist on orders (answer: only orders_pkey on order_id).
SELECT indexname, indexdef FROM pg_indexes WHERE tablename = 'orders';
