-- Northwind SQL Server
SELECT CustomerID, OrderID, OrderDate, ROW_NUMBER() OVER (PARTITION BY CustomerID ORDER BY OrderDate, OrderID) AS rn FROM dbo.Orders ORDER BY CustomerID, rn;
SELECT CustomerID, OrderID, OrderDate, Freight, SUM(Freight) OVER (PARTITION BY CustomerID ORDER BY OrderDate, OrderID) AS running_freight FROM dbo.Orders ORDER BY CustomerID, OrderDate, OrderID;
SELECT CategoryID, ProductName, UnitPrice, RANK() OVER (PARTITION BY CategoryID ORDER BY UnitPrice DESC) AS price_rank FROM dbo.Products ORDER BY CategoryID, price_rank;
-- Northwind PostgreSQL
SELECT customer_id, order_id, order_date, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date, order_id) AS rn FROM orders ORDER BY customer_id, rn;
SELECT customer_id, order_id, order_date, freight, SUM(freight) OVER (PARTITION BY customer_id ORDER BY order_date, order_id) AS running_freight FROM orders ORDER BY customer_id, order_date, order_id;
SELECT category_id, product_name, unit_price, RANK() OVER (PARTITION BY category_id ORDER BY unit_price DESC) AS price_rank FROM products ORDER BY category_id, price_rank;
-- Chinook SQL Server
SELECT CustomerId, InvoiceId, InvoiceDate, Total, SUM(Total) OVER (PARTITION BY CustomerId ORDER BY InvoiceDate, InvoiceId) AS running_total FROM dbo.Invoice ORDER BY CustomerId, InvoiceDate, InvoiceId;
-- Chinook PostgreSQL
SELECT customer_id, invoice_id, invoice_date, total, SUM(total) OVER (PARTITION BY customer_id ORDER BY invoice_date, invoice_id) AS running_total FROM invoice ORDER BY customer_id, invoice_date, invoice_id;
