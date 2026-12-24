-- ===== SQL Server, database Northwind =====

-- Window 1: start transaction, do not commit
BEGIN TRANSACTION;
UPDATE dbo.Products SET UnitPrice = UnitPrice WHERE ProductID = 1;

-- Window 2: same row, watch it wait
UPDATE dbo.Products SET UnitPrice = UnitPrice WHERE ProductID = 1;

-- Window 3: while Window 2 waits, find blocker
EXEC sp_who2;

SELECT session_id, blocking_session_id, wait_type, wait_time
FROM sys.dm_exec_requests
WHERE blocking_session_id <> 0;

-- Window 1: release lock
ROLLBACK;

-- ===== PostgreSQL, database Northwind =====

-- Window 1
BEGIN;
UPDATE products SET unit_price = unit_price WHERE product_id = 1;

-- Window 2
UPDATE products SET unit_price = unit_price WHERE product_id = 1;

-- Window 3
SELECT pid, state, wait_event_type, wait_event, query
FROM pg_stat_activity
WHERE datname = 'Northwind' AND state <> 'idle';

-- Window 1
ROLLBACK;
