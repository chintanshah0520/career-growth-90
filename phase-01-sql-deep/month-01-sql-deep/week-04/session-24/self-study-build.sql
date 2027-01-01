-- Question: Report 6 top customer per ShipCountry.
-- Output ship country, customer ID, company name, total value.
-- Use RANK in CTE, keep rank 1, keep ties. Hand-check one country plain grouped query.

-- Answer SQL Server Northwind
WITH total_order AS (
    SELECT o.ShipCountry, o.CustomerID, c.CompanyName,
           SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) AS total_value,
           RANK() OVER (
               PARTITION BY o.ShipCountry
               ORDER BY SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) DESC
           ) AS rn
    FROM dbo.Orders o
    JOIN dbo.[Order Details] od ON od.OrderID = o.OrderID
    JOIN dbo.Customers c ON c.CustomerID = o.CustomerID
    GROUP BY o.ShipCountry, o.CustomerID, c.CompanyName
)
SELECT ShipCountry, CustomerID, CompanyName, total_value
FROM total_order
WHERE rn = 1;

-- Answer PostgreSQL Northwind
WITH total_order AS (
    SELECT o.ship_country, o.customer_id, c.company_name,
           SUM(od.quantity * od.unit_price * (1 - od.discount)) AS total_value,
           RANK() OVER (
               PARTITION BY o.ship_country
               ORDER BY SUM(od.quantity * od.unit_price * (1 - od.discount)) DESC
           ) AS rn
    FROM orders o
    JOIN order_details od ON od.order_id = o.order_id
    JOIN customers c ON c.customer_id = o.customer_id
    GROUP BY o.ship_country, o.customer_id, c.company_name
)
SELECT ship_country, customer_id, company_name, total_value
FROM total_order
WHERE rn = 1;

-- Hand-check Austria SQL Server
SELECT o.ShipCountry, o.CustomerID, c.CompanyName,
       SUM(od.Quantity * od.UnitPrice * (1 - od.Discount)) AS total_value
FROM dbo.Orders o
JOIN dbo.[Order Details] od ON od.OrderID = o.OrderID
JOIN dbo.Customers c ON c.CustomerID = o.CustomerID
WHERE o.ShipCountry = 'Austria'
GROUP BY o.ShipCountry, o.CustomerID, c.CompanyName
ORDER BY total_value DESC;

-- Hand-check Austria PostgreSQL
SELECT o.ship_country, o.customer_id, c.company_name,
       SUM(od.quantity * od.unit_price * (1 - od.discount)) AS total_value
FROM orders o
JOIN order_details od ON od.order_id = o.order_id
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.ship_country = 'Austria'
GROUP BY o.ship_country, o.customer_id, c.company_name
ORDER BY total_value DESC;
