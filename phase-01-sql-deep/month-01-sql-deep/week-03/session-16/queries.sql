-- SQL Server Northwind, Ctrl+M
SELECT o.ShipCountry, COUNT(*) AS line_count, SUM(od.Quantity) AS total_qty
FROM dbo.Orders o
JOIN dbo.[Order Details] od ON od.OrderID = o.OrderID
GROUP BY o.ShipCountry
ORDER BY total_qty DESC;

UPDATE STATISTICS dbo.Orders;
UPDATE STATISTICS dbo.[Order Details];
-- Re-run query above.

-- PostgreSQL Northwind
EXPLAIN (ANALYZE, BUFFERS)
SELECT o.ship_country, COUNT(*) AS line_count, SUM(od.quantity) AS total_qty
FROM orders o
JOIN order_details od ON od.order_id = o.order_id
GROUP BY o.ship_country
ORDER BY total_qty DESC;

ANALYZE orders;
ANALYZE order_details;
-- Re-run EXPLAIN query above.
