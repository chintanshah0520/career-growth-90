-- Session 8 queries, Sun 20 Dec 2026
-- SQL Server Northwind
SET STATISTICS IO ON;
SELECT OrderID, OrderDate, ShipCountry FROM dbo.Orders WHERE YEAR(OrderDate) = 1997;
SELECT OrderID, OrderDate, ShipCountry FROM dbo.Orders
WHERE OrderDate >= '1997-01-01' AND OrderDate < '1998-01-01';
SELECT OrderID, OrderDate, ShipCountry FROM dbo.Orders
WHERE YEAR(OrderDate) = 1997 AND MONTH(OrderDate) = 6;
SELECT OrderID, OrderDate, ShipCountry FROM dbo.Orders
WHERE OrderDate >= '1997-06-01' AND OrderDate < '1997-07-01';
SET STATISTICS IO OFF;
-- Germany join: Merge Join
SELECT c.CompanyName, o.OrderID, o.OrderDate
FROM dbo.Customers c JOIN dbo.Orders o ON o.CustomerID = c.CustomerID
WHERE c.Country = 'Germany';

-- PostgreSQL Northwind: Hash Join 122 rows 0.729 ms
EXPLAIN (ANALYZE, BUFFERS)
SELECT c.company_name, o.order_id, o.order_date
FROM customers c JOIN orders o ON o.customer_id = c.customer_id
WHERE c.country = 'Germany';
