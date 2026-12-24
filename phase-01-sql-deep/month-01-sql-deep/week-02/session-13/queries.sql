-- PostgreSQL Round 1 / Round 2 isolation
BEGIN;
SELECT product_id, unit_price FROM products WHERE product_id = 1;
-- Window 2: UPDATE products SET unit_price = unit_price + 1 WHERE product_id = 1;
SELECT product_id, unit_price FROM products WHERE product_id = 1;
COMMIT;

BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT product_id, unit_price FROM products WHERE product_id = 1;
-- Window 2 update again
SELECT product_id, unit_price FROM products WHERE product_id = 1;
COMMIT;

-- SQL Server Round 1 / Round 2
BEGIN TRANSACTION;
SELECT ProductID, UnitPrice FROM dbo.Products WHERE ProductID = 1;
-- Window 2 update
SELECT ProductID, UnitPrice FROM dbo.Products WHERE ProductID = 1;
COMMIT;

SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
BEGIN TRANSACTION;
SELECT ProductID, UnitPrice FROM dbo.Products WHERE ProductID = 1;
-- Window 2 update
SELECT ProductID, UnitPrice FROM dbo.Products WHERE ProductID = 1;
COMMIT;
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

-- Project 1 final
SET STATISTICS IO ON; SET STATISTICS TIME ON;
SELECT o.OrderDate, o.Freight, o.ShipName, c.ContactName, od.Quantity
FROM Orders o
JOIN Customers c ON o.CustomerID = c.CustomerID
JOIN [Order Details] od ON o.OrderID = od.OrderID
WHERE o.RequiredDate >= '1998-04-01' AND o.RequiredDate < '1998-05-01'
ORDER BY o.OrderDate;
SET STATISTICS IO OFF; SET STATISTICS TIME OFF;
