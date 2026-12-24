SELECT CustomerID, order_year, order_count FROM (SELECT CustomerID, YEAR(OrderDate) AS order_year, COUNT(*) AS order_count FROM dbo.Orders GROUP BY CustomerID, YEAR(OrderDate)) AS yearly WHERE order_year = 1997 AND order_count >= 5 ORDER BY order_count DESC;
WITH yearly AS (SELECT CustomerID, YEAR(OrderDate) AS order_year, COUNT(*) AS order_count FROM dbo.Orders GROUP BY CustomerID, YEAR(OrderDate)) SELECT CustomerID, order_year, order_count FROM yearly WHERE order_year = 1997 AND order_count >= 5 ORDER BY order_count DESC;
SELECT customer_id, order_year, order_count FROM (SELECT customer_id, EXTRACT(YEAR FROM order_date)::int AS order_year, COUNT(*) AS order_count FROM orders GROUP BY customer_id, EXTRACT(YEAR FROM order_date)) AS yearly WHERE order_year = 1997 AND order_count >= 5 ORDER BY order_count DESC;
WITH yearly AS (SELECT customer_id, EXTRACT(YEAR FROM order_date)::int AS order_year, COUNT(*) AS order_count FROM orders GROUP BY customer_id, EXTRACT(YEAR FROM order_date)) SELECT customer_id, order_year, order_count FROM yearly WHERE order_year = 1997 AND order_count >= 5 ORDER BY order_count DESC;
CREATE NONCLUSTERED INDEX ix_od_cover ON [Order Details](OrderID) INCLUDE (Quantity);
SET STATISTICS IO ON; SET STATISTICS TIME ON;
SELECT o.OrderDate, o.Freight, o.ShipName, c.ContactName, od.Quantity FROM Orders o JOIN Customers c ON o.CustomerID = c.CustomerID JOIN [Order Details] od ON o.OrderID = od.OrderID WHERE o.RequiredDate >= '1998-04-01' AND o.RequiredDate < '1998-05-01' ORDER BY o.OrderDate;
SET STATISTICS IO OFF; SET STATISTICS TIME OFF;
