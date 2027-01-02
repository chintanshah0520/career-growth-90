-- Session 27 queries
-- Task1 SQL Server Northwind
SELECT OrderID, OrderDate, ShipCountry
FROM dbo.Orders
WHERE ShipCountry = 'Germany';

CREATE INDEX IX_ShipCountry
ON dbo.Orders (ShipCountry)
INCLUDE (OrderDate);

SELECT OrderID, OrderDate, ShipCountry
FROM dbo.Orders
WHERE ShipCountry = 'Germany';

-- Task2 PostgreSQL Northwind
SELECT indexname, indexdef
FROM pg_indexes
WHERE tablename = 'orders'
ORDER BY indexname;

EXPLAIN (ANALYZE, BUFFERS)
SELECT customer_id, order_date, freight
FROM orders
WHERE customer_id = 'VINET';

-- Wider design only, not created:
-- CREATE INDEX idx_orders_customer_id_new
-- ON orders (customer_id)
-- INCLUDE (order_date, freight, ship_country, required_date);

-- Task3 SQL Server Northwind
WITH order_freight AS (
    SELECT OrderID, CustomerID, OrderDate, Freight,
           RANK() OVER (PARTITION BY CustomerID ORDER BY Freight DESC) AS rn
    FROM dbo.Orders
)
SELECT OrderID, CustomerID, OrderDate, Freight, rn
FROM order_freight
ORDER BY CustomerID, rn;

-- Task4 SQL Server Northwind final
WITH running_total AS (
    SELECT YEAR(o.OrderDate) AS out_year,
           MONTH(o.OrderDate) AS out_month,
           DATENAME(MONTH, o.OrderDate) AS month_name,
           SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS monthly_total
    FROM dbo.Orders o
    JOIN dbo.[Order Details] od ON o.OrderID = od.OrderID
    GROUP BY YEAR(o.OrderDate), MONTH(o.OrderDate), DATENAME(MONTH, o.OrderDate)
)
SELECT out_year, out_month, month_name, monthly_total,
       SUM(monthly_total) OVER (ORDER BY out_year, out_month) AS running_tot
FROM running_total
ORDER BY out_year, out_month;

-- Task5 PostgreSQL Northwind words
-- A BEGIN; UPDATE products SET unit_price=unit_price WHERE product_id=1;
-- B UPDATE same row waits.
-- C SELECT runs old committed value.

-- Task6 PostgreSQL Northwind
EXPLAIN (ANALYZE, BUFFERS)
SELECT c.company_name, COUNT(*) AS order_count
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.company_name
ORDER BY order_count DESC;

-- Chinook PostgreSQL
SELECT invoice_id, customer_id, invoice_date, total,
       RANK() OVER (PARTITION BY customer_id ORDER BY total DESC) AS rn
FROM invoice
ORDER BY customer_id, rn;
