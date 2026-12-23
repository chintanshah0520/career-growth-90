-- ===== Deadlock, SQL Server Northwind =====
-- Window 1
BEGIN TRANSACTION;
UPDATE dbo.Products SET UnitPrice = UnitPrice WHERE ProductID = 1;
WAITFOR DELAY '00:00:05';
UPDATE dbo.Products SET UnitPrice = UnitPrice WHERE ProductID = 2;
COMMIT;

-- Window 2 (start within 5 seconds) — victim
BEGIN TRANSACTION;
UPDATE dbo.Products SET UnitPrice = UnitPrice WHERE ProductID = 2;
WAITFOR DELAY '00:00:05';
UPDATE dbo.Products SET UnitPrice = UnitPrice WHERE ProductID = 1;
COMMIT;

-- ===== Deadlock, PostgreSQL Northwind =====
-- Window 1: BEGIN; UPDATE products SET unit_price = unit_price WHERE product_id = 1;
-- Window 2: BEGIN; UPDATE products SET unit_price = unit_price WHERE product_id = 2;
-- Window 1: UPDATE products SET unit_price = unit_price WHERE product_id = 2;
-- Window 2: UPDATE products SET unit_price = unit_price WHERE product_id = 1;

-- ===== Lock syntax =====
-- SQL Server row / table / page / skip
BEGIN TRANSACTION;
SELECT * FROM dbo.Products WITH (UPDLOCK, ROWLOCK) WHERE ProductID = 1;
COMMIT;

BEGIN TRANSACTION;
SELECT * FROM dbo.Products WITH (TABLOCKX);
COMMIT;

SELECT TOP 1 * FROM dbo.Products WITH (UPDLOCK, READPAST, ROWLOCK);

-- PostgreSQL row / table / skip
BEGIN;
SELECT * FROM products WHERE product_id = 1 FOR UPDATE;
COMMIT;

BEGIN;
LOCK TABLE products IN ACCESS EXCLUSIVE MODE;
COMMIT;

SELECT * FROM products WHERE product_id = 1 FOR UPDATE SKIP LOCKED;
