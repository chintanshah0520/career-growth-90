-- Session 3 practical queries
-- SQL Server: SSMS, localhost, database Northwind
-- PostgreSQL: pgAdmin/Neon, lowercase underscore names

-- ============================================================
-- SQL Server: build the two index kinds on a copy
-- (real Orders table untouched)
-- ============================================================
SELECT OrderID, CustomerID, OrderDate, ShipCountry
INTO dbo.OrdersIndexPractice FROM dbo.Orders;

CREATE CLUSTERED INDEX CX_OrdersIndexPractice_OrderID
ON dbo.OrdersIndexPractice(OrderID);

CREATE NONCLUSTERED INDEX IX_OrdersIndexPractice_ShipCountry
ON dbo.OrdersIndexPractice(ShipCountry);

-- Run both with Ctrl+M.
-- Result: OrderID = 10248 -> Clustered Index SEEK (one row, all columns there).
--         ShipCountry = 'Germany' -> SCAN (122 rows; the nonclustered index
--         holds ShipCountry + OrderID only, OrderDate would need a Key
--         Lookup per row, so scanning once is cheaper; no lookup appeared).
SELECT OrderID, OrderDate, ShipCountry
FROM dbo.OrdersIndexPractice WHERE OrderID = 10248;

SELECT OrderID, OrderDate, ShipCountry
FROM dbo.OrdersIndexPractice WHERE ShipCountry = 'Germany';

-- ============================================================
-- Query Store: enable, run the Germany query 3 times, then
-- Object Explorer -> Northwind -> Query Store ->
-- Top Resource Consuming Queries -> find the query.
-- Result: Executions count = 14, Average Duration = 2.07 ms.
-- ============================================================
ALTER DATABASE Northwind SET QUERY_STORE = ON (OPERATION_MODE = READ_WRITE);

SELECT OrderID, OrderDate, ShipCountry FROM dbo.Orders
WHERE ShipCountry = 'Germany' ORDER BY OrderDate DESC;

-- ============================================================
-- Break it: duplicate indexes.
-- Result: NEITHER duplicate was used — the plan used the clustered index
-- (scan). A duplicate index gives no read benefit but every INSERT/UPDATE
-- still pays to maintain it: pure write cost, zero gain.
-- ============================================================
CREATE NONCLUSTERED INDEX IX_Orders_ShipCountry_Dup1 ON dbo.Orders(ShipCountry);
CREATE NONCLUSTERED INDEX IX_Orders_ShipCountry_Dup2 ON dbo.Orders(ShipCountry);

SELECT OrderID, OrderDate, ShipCountry FROM dbo.Orders
WHERE ShipCountry = 'Germany' ORDER BY OrderDate DESC;

-- Clean up
DROP INDEX IX_Orders_ShipCountry_Dup1 ON dbo.Orders;
DROP INDEX IX_Orders_ShipCountry_Dup2 ON dbo.Orders;
DROP TABLE dbo.OrdersIndexPractice;

-- ============================================================
-- PostgreSQL equivalent (indexes are the nonclustered kind;
-- the table is a heap and every index points to rows)
-- ============================================================
CREATE INDEX idx_orders_ship_country_practice ON orders(ship_country);

EXPLAIN ANALYZE
SELECT order_id, order_date, ship_country
FROM orders WHERE ship_country = 'Germany';

DROP INDEX idx_orders_ship_country_practice;
