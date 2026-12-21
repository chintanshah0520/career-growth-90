-- Q1 SQL Server (user, correct)
SELECT OrderID, CustomerID, OrderDate, Freight, RANK() OVER (PARTITION BY CustomerID ORDER BY Freight DESC) AS freight_rank FROM Orders;
-- Q1 PostgreSQL
SELECT order_id, customer_id, order_date, freight, RANK() OVER (PARTITION BY customer_id ORDER BY freight DESC) AS freight_rank FROM orders;
-- Q2 corrected: no ORDER BY inside OVER (else running average)
SELECT ProductName, UnitPrice, AVG(UnitPrice) OVER (PARTITION BY CategoryID) AS category_avg FROM Products;
SELECT product_name, unit_price, AVG(unit_price) OVER (PARTITION BY category_id) AS category_avg FROM products;
-- Window keeps 77 rows; GROUP BY gives 1 row per category.
