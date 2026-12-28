-- Session 19 practical queries

-- Olist count check, SQL Server database olist
USE olist;
GO
SELECT 'customers' AS table_name, COUNT(*) AS rows_count FROM dbo.olist_customers_dataset
UNION ALL SELECT 'geolocation', COUNT(*) FROM dbo.olist_geolocation_dataset
UNION ALL SELECT 'order_items', COUNT(*) FROM dbo.olist_order_items_dataset
UNION ALL SELECT 'order_payments', COUNT(*) FROM dbo.olist_order_payments_dataset
UNION ALL SELECT 'order_reviews', COUNT(*) FROM dbo.olist_order_reviews_dataset
UNION ALL SELECT 'orders', COUNT(*) FROM dbo.olist_orders_dataset
UNION ALL SELECT 'products', COUNT(*) FROM dbo.olist_products_dataset
UNION ALL SELECT 'sellers', COUNT(*) FROM dbo.olist_sellers_dataset
UNION ALL SELECT 'category_translation', COUNT(*) FROM dbo.product_category_name_translation
ORDER BY table_name;
GO

-- Report 1 SQL Server: monthly sales totals, 1997
USE Northwind;
GO
SELECT YEAR(o.OrderDate) AS order_year,
       MONTH(o.OrderDate) AS order_month,
       COUNT(DISTINCT o.OrderID) AS order_count,
       SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS total_value
FROM dbo.Orders o
JOIN dbo.[Order Details] od ON od.OrderID = o.OrderID
WHERE o.OrderDate >= '1997-01-01'
  AND o.OrderDate < '1998-01-01'
GROUP BY YEAR(o.OrderDate), MONTH(o.OrderDate)
ORDER BY order_year, order_month;
GO

-- Report 1 PostgreSQL: monthly sales totals, 1997
SELECT EXTRACT(YEAR FROM o.order_date)::int AS order_year,
       EXTRACT(MONTH FROM o.order_date)::int AS order_month,
       COUNT(DISTINCT o.order_id) AS order_count,
       SUM(od.unit_price * od.quantity * (1 - od.discount)) AS total_value
FROM orders o
JOIN order_details od ON od.order_id = o.order_id
WHERE o.order_date >= '1997-01-01'
  AND o.order_date < '1998-01-01'
GROUP BY EXTRACT(YEAR FROM o.order_date),
         EXTRACT(MONTH FROM o.order_date)
ORDER BY order_year, order_month;

-- Report 2 SQL Server: top 10 customers by total value
USE Northwind;
GO
WITH CustomerTotals AS
(
    SELECT c.CustomerID,
           c.CompanyName,
           COUNT(DISTINCT o.OrderID) AS order_count,
           SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS total_value
    FROM dbo.Customers c
    JOIN dbo.Orders o ON o.CustomerID = c.CustomerID
    JOIN dbo.[Order Details] od ON od.OrderID = o.OrderID
    GROUP BY c.CustomerID, c.CompanyName
),
Ranked AS
(
    SELECT CustomerID,
           CompanyName,
           order_count,
           total_value,
           RANK() OVER (ORDER BY total_value DESC) AS value_rank
    FROM CustomerTotals
)
SELECT TOP (10)
       value_rank,
       CustomerID,
       CompanyName,
       order_count,
       total_value
FROM Ranked
ORDER BY total_value DESC, CustomerID;
GO

-- Report 2 PostgreSQL: top 10 customers by total value
WITH customer_totals AS
(
    SELECT c.customer_id,
           c.company_name,
           COUNT(DISTINCT o.order_id) AS order_count,
           SUM(od.unit_price * od.quantity * (1 - od.discount)) AS total_value
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
    JOIN order_details od ON od.order_id = o.order_id
    GROUP BY c.customer_id, c.company_name
),
ranked AS
(
    SELECT customer_id,
           company_name,
           order_count,
           total_value,
           RANK() OVER (ORDER BY total_value DESC) AS value_rank
    FROM customer_totals
)
SELECT value_rank,
       customer_id,
       company_name,
       order_count,
       total_value
FROM ranked
ORDER BY total_value DESC, customer_id
LIMIT 10;
