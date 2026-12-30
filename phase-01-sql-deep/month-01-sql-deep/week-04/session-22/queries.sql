-- Session 22 — Data types done right + EXPLAIN, deeper
-- Plan date: Tue 29 Dec 2026

/* Practical 1 — PostgreSQL, database Northwind
Practice tables created in session. */
DROP TABLE IF EXISTS orders_lazy_types;
CREATE TABLE orders_lazy_types (
    order_id text,
    order_date text,
    freight double precision,
    ship_country varchar(200)
);
INSERT INTO orders_lazy_types VALUES
('10248','04/07/1996',32.38,'France'),
('10249','05/07/1996',11.61,'Germany'),
('10250','08/07/1996',65.83,'Brazil'),
('10251','15/01/1997',41.34,'France');

DROP TABLE IF EXISTS orders_right_types;
CREATE TABLE orders_right_types (
    order_id int,
    order_date date,
    freight numeric(10,2),
    ship_country varchar(15)
);
INSERT INTO orders_right_types VALUES
(10248,'1996-07-04',32.38,'France'),
(10249,'1996-07-05',11.61,'Germany'),
(10250,'1996-07-08',65.83,'Brazil'),
(10251,'1997-01-15',41.34,'France');

SELECT order_id, order_date
FROM orders_lazy_types
ORDER BY order_date;

SELECT order_id, order_date
FROM orders_right_types
ORDER BY order_date;

-- Result: lazy 4 rows wrong, right 1 row correct.
SELECT order_id, order_date
FROM orders_lazy_types
WHERE order_date >= '01/01/1997';

SELECT order_id, order_date
FROM orders_right_types
WHERE order_date >= '1997-01-01';

-- Result: both display 151.16.
SELECT SUM(freight) AS lazy_sum
FROM orders_lazy_types;

SELECT SUM(freight) AS right_sum
FROM orders_right_types;

/* Practical 2 — SQL Server, database Northwind
Practice tables created in session. */
DROP TABLE IF EXISTS dbo.OrdersLazyTypes;
CREATE TABLE dbo.OrdersLazyTypes (
    OrderID varchar(20),
    OrderDate varchar(20),
    Freight float,
    ShipCountry nvarchar(200)
);
INSERT INTO dbo.OrdersLazyTypes VALUES
('10248','04/07/1996',32.38,'France'),
('10249','05/07/1996',11.61,'Germany'),
('10250','08/07/1996',65.83,'Brazil'),
('10251','15/01/1997',41.34,'France');

DROP TABLE IF EXISTS dbo.OrdersRightTypes;
CREATE TABLE dbo.OrdersRightTypes (
    OrderID int,
    OrderDate date,
    Freight decimal(10,2),
    ShipCountry nvarchar(15)
);
INSERT INTO dbo.OrdersRightTypes VALUES
(10248,'1996-07-04',32.38,'France'),
(10249,'1996-07-05',11.61,'Germany'),
(10250,'1996-07-08',65.83,'Brazil'),
(10251,'1997-01-15',41.34,'France');

SELECT OrderID, OrderDate
FROM dbo.OrdersLazyTypes
ORDER BY OrderDate;

SELECT OrderID, OrderDate
FROM dbo.OrdersRightTypes
ORDER BY OrderDate;

-- Result: lazy 4 rows wrong, right 1 row correct.
SELECT OrderID, OrderDate
FROM dbo.OrdersLazyTypes
WHERE OrderDate >= '01/01/1997';

SELECT OrderID, OrderDate
FROM dbo.OrdersRightTypes
WHERE OrderDate >= '1997-01-01';

-- Result: both display 151.16.
SELECT SUM(Freight) AS lazy_sum
FROM dbo.OrdersLazyTypes;

SELECT SUM(Freight) AS right_sum
FROM dbo.OrdersRightTypes;

/* Practical 3 — PostgreSQL, database Northwind
Loaded customers/orders.
Result: Sort rows=89 actual=89, HashAggregate,
Hash Join, Seq Scan orders 830, Seq Scan customers 91,
Planning 13.707 ms, Execution 4.716 ms. */
EXPLAIN (ANALYZE, BUFFERS)
SELECT c.company_name,
       COUNT(*) AS order_count,
       SUM(o.freight) AS total_freight
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.company_name
ORDER BY total_freight DESC;

/* Practical 4 — PostgreSQL, database Pagila
Loaded film/inventory/rental/payment.
Index listing first. */
SELECT tablename,indexname,indexdef
FROM pg_indexes
WHERE tablename IN ('film','inventory','rental','payment')
ORDER BY tablename,indexname;

/* Result top: CAT CONEHEADS 122 rentals 640.78 revenue.
Plan: Append 55 payment partitions, estimate 200 vs
actual 51056, Nested Loop index scans loops=51056,
HashAggregate spill, Sort external merge spill,
Planning 338.450 ms, Execution 1241.963 ms. */
EXPLAIN (ANALYZE, BUFFERS)
SELECT f.title,
       COUNT(*) AS rentals,
       SUM(p.amount) AS revenue
FROM rental r
JOIN inventory i ON i.inventory_id = r.inventory_id
JOIN film f ON f.film_id = i.film_id
JOIN payment p ON p.rental_id = r.rental_id
GROUP BY f.title
ORDER BY revenue DESC
LIMIT 10;

/* Practical 5 — SQL Server, database Northwind
Ctrl+M actual plan first.
Result: Index Seek cost 58%, estimated 830 actual 830,
Inner join, Stream Aggregate, Sort yes. */
SELECT c.CompanyName,
       COUNT(*) AS order_count,
       SUM(o.Freight) AS total_freight
FROM dbo.Customers c
JOIN dbo.Orders o ON o.CustomerID = c.CustomerID
GROUP BY c.CompanyName
ORDER BY total_freight DESC;

/* Cleanup practice tables.
PostgreSQL Northwind: */
DROP TABLE orders_lazy_types;
DROP TABLE orders_right_types;

/* SQL Server Northwind: */
DROP TABLE dbo.OrdersLazyTypes;
DROP TABLE dbo.OrdersRightTypes;
