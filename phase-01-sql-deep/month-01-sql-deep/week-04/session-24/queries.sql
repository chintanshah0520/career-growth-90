-- Report 4 SQL Server Northwind
SELECT p.ProductID, p.ProductName
FROM dbo.Products p
LEFT JOIN dbo.[Order Details] od ON od.ProductID = p.ProductID
WHERE od.ProductID IS NULL;

SELECT p.ProductID, p.ProductName
FROM dbo.Products p
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.[Order Details] od WHERE od.ProductID = p.ProductID
);

-- Report 4 PostgreSQL Northwind
EXPLAIN (ANALYZE, BUFFERS)
SELECT p.product_id, p.product_name
FROM products p
LEFT JOIN order_details od ON od.product_id = p.product_id
WHERE od.product_id IS NULL;

EXPLAIN (ANALYZE, BUFFERS)
SELECT p.product_id, p.product_name
FROM products p
WHERE NOT EXISTS (
    SELECT 1 FROM order_details od WHERE od.product_id = p.product_id
);

-- Report 5 SQL Server Northwind
WITH monthly AS (
    SELECT YEAR(o.OrderDate) AS order_year,
           MONTH(o.OrderDate) AS order_month,
           SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS month_value
    FROM dbo.Orders o
    JOIN dbo.[Order Details] od ON od.OrderID = o.OrderID
    GROUP BY YEAR(o.OrderDate), MONTH(o.OrderDate)
)
SELECT order_year, order_month, month_value,
       SUM(month_value) OVER (ORDER BY order_year, order_month) AS running_value
FROM monthly
ORDER BY order_year, order_month;

-- Report 5 PostgreSQL Northwind
WITH monthly AS (
    SELECT EXTRACT(YEAR FROM o.order_date)::int AS order_year,
           EXTRACT(MONTH FROM o.order_date)::int AS order_month,
           SUM(od.unit_price * od.quantity * (1 - od.discount)) AS month_value
    FROM orders o
    JOIN order_details od ON od.order_id = o.order_id
    GROUP BY EXTRACT(YEAR FROM o.order_date), EXTRACT(MONTH FROM o.order_date)
)
SELECT order_year, order_month, month_value,
       SUM(month_value) OVER (ORDER BY order_year, order_month) AS running_value
FROM monthly
ORDER BY order_year, order_month;
