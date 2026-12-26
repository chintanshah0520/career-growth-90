/* Session 17 — Parameter sniffing, safe approach */
/* SQL Server sections run in SSMS. PostgreSQL sections run in pgAdmin/Neon. */

/* ============================================================
   Practical 1 — SQL Server Northwind, small and big customers
   ============================================================ */
USE Northwind;
GO

SELECT TOP 5 CustomerID, COUNT(*) AS order_count
FROM dbo.Orders
GROUP BY CustomerID
ORDER BY order_count ASC;

SELECT TOP 5 CustomerID, COUNT(*) AS order_count
FROM dbo.Orders
GROUP BY CustomerID
ORDER BY order_count DESC;
GO

/* Result: CENTC 1 smallest, SAVEA 31 biggest. */

/* ============================================================
   Practical 1 — PostgreSQL Northwind, small and big customers
   Run in pgAdmin/Neon, database Northwind.
   ============================================================ */
/*
SELECT customer_id, COUNT(*) AS order_count
FROM orders
GROUP BY customer_id
ORDER BY order_count ASC
LIMIT 5;

SELECT customer_id, COUNT(*) AS order_count
FROM orders
GROUP BY customer_id
ORDER BY order_count DESC
LIMIT 5;
*/

/* ============================================================
   Practical 2 — SQL Server procedure, small first then big
   ============================================================ */
USE Northwind;
GO

DROP PROCEDURE IF EXISTS dbo.usp_OrdersByCustomer;
GO

CREATE PROCEDURE dbo.usp_OrdersByCustomer @CustomerID nchar(5)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT OrderID, OrderDate, Freight, ShipCountry
    FROM dbo.Orders
    WHERE CustomerID = @CustomerID
    ORDER BY OrderDate;
END;
GO

SET STATISTICS IO ON;

EXEC dbo.usp_OrdersByCustomer @CustomerID = 'CENTC';
EXEC dbo.usp_OrdersByCustomer @CustomerID = 'SAVEA';
EXEC dbo.usp_OrdersByCustomer @CustomerID = 'SAVEA' WITH RECOMPILE;

SET STATISTICS IO OFF;
GO

/* Result:
   CENTC estimated 1 actual 1, Nested Loops + Index Seek + Key Lookup, reads 4.
   SAVEA cached estimated 1 actual 31, same shape, reads 64.
   SAVEA WITH RECOMPILE estimated 31 actual 31, Index Scan + Sort, reads 22.
*/

DECLARE @CustomerID nchar(5) = 'ALFKI';

SELECT OrderID, OrderDate, Freight, ShipCountry
FROM dbo.Orders
WHERE CustomerID = @CustomerID
ORDER BY OrderDate;
GO

DECLARE @CustomerID2 nchar(5) = 'SAVEA';

SELECT OrderID, OrderDate, Freight, ShipCountry
FROM dbo.Orders
WHERE CustomerID = @CustomerID2
ORDER BY OrderDate
OPTION (RECOMPILE);
GO

/* Query Store check:
   Object Explorer -> Northwind -> Query Store -> Top Resource Consuming Queries
   -> procedure query -> count plan shapes.
*/

/* ============================================================
   Practical 3 — PostgreSQL literal vs prepared, Northwind
   Run in pgAdmin/Neon, database Northwind.
   ============================================================ */
/*
EXPLAIN ANALYZE
SELECT order_id, order_date, freight, ship_country
FROM orders
WHERE customer_id = 'ALFKI'
ORDER BY order_date;

PREPARE orders_by_customer(text) AS
SELECT order_id, order_date, freight, ship_country
FROM orders
WHERE customer_id = $1
ORDER BY order_date;

EXPLAIN EXECUTE orders_by_customer('ALFKI');

EXECUTE orders_by_customer('ALFKI');
EXECUTE orders_by_customer('ALFKI');
EXECUTE orders_by_customer('ALFKI');
EXECUTE orders_by_customer('ALFKI');
EXECUTE orders_by_customer('ALFKI');
EXECUTE orders_by_customer('ALFKI');

EXPLAIN EXECUTE orders_by_customer('ALFKI');

DEALLOCATE orders_by_customer;
*/

/* Result:
   Literal/custom estimated 6 actual 6, Bitmap Index Scan + Bitmap Heap Scan + Sort.
   Generic estimated 9, same shape, customer_id = $1.
*/

/* ============================================================
   Practical 4A — AdventureWorks, SQL Server
   ============================================================ */
USE AdventureWorks;
GO

SELECT i.name, i.type_desc, i.is_unique, c.name AS column_name,
       ic.key_ordinal, ic.is_included_column
FROM sys.indexes i
JOIN sys.index_columns ic
  ON i.object_id = ic.object_id
 AND i.index_id = ic.index_id
JOIN sys.columns c
  ON ic.object_id = c.object_id
 AND ic.column_id = c.column_id
WHERE i.object_id = OBJECT_ID('Sales.SalesOrderHeader')
ORDER BY i.name, ic.key_ordinal, ic.index_column_id;

SELECT TOP 5 CustomerID, COUNT(*) AS order_count
FROM Sales.SalesOrderHeader
GROUP BY CustomerID
ORDER BY order_count ASC;

SELECT TOP 5 CustomerID, COUNT(*) AS order_count
FROM Sales.SalesOrderHeader
GROUP BY CustomerID
ORDER BY order_count DESC;
GO

CREATE OR ALTER PROCEDURE dbo.usp_AWOrdersByCustomer @CustomerID int
AS
SELECT SalesOrderID, OrderDate, TotalDue
FROM Sales.SalesOrderHeader
WHERE CustomerID = @CustomerID
ORDER BY OrderDate;
GO

DECLARE @SmallCustomerID int;
DECLARE @BigCustomerID int;

SELECT TOP 1 @SmallCustomerID = CustomerID
FROM Sales.SalesOrderHeader
GROUP BY CustomerID
ORDER BY COUNT(*) ASC;

SELECT TOP 1 @BigCustomerID = CustomerID
FROM Sales.SalesOrderHeader
GROUP BY CustomerID
ORDER BY COUNT(*) DESC;

SET STATISTICS IO ON;

EXEC dbo.usp_AWOrdersByCustomer @CustomerID = @SmallCustomerID;
EXEC dbo.usp_AWOrdersByCustomer @CustomerID = @BigCustomerID;
EXEC dbo.usp_AWOrdersByCustomer @CustomerID = @BigCustomerID WITH RECOMPILE;

SET STATISTICS IO OFF;
GO

/* Result:
   Small estimated 3 actual 1, Seek, reads 5.
   Big cached estimated 3 actual 28, Seek, reads 86.
   Big WITH RECOMPILE estimated 3 actual 28, Seek, reads 86.
*/

/* ============================================================
   Practical 4B — Bookings, PostgreSQL
   Run in pgAdmin, database bookings.
   ============================================================ */
/*
SELECT indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'bookings'
  AND tablename = 'ticket_flights';

SELECT fare_conditions, COUNT(*) AS rows_count
FROM bookings.ticket_flights
GROUP BY fare_conditions
ORDER BY rows_count DESC;

PREPARE flights_by_class(text) AS
SELECT ticket_no, flight_id, amount
FROM bookings.ticket_flights
WHERE fare_conditions = $1
ORDER BY amount DESC
LIMIT 10;

EXPLAIN EXECUTE flights_by_class('Business');

EXECUTE flights_by_class('Economy');
EXECUTE flights_by_class('Economy');
EXECUTE flights_by_class('Economy');
EXECUTE flights_by_class('Economy');
EXECUTE flights_by_class('Economy');
EXECUTE flights_by_class('Economy');

EXPLAIN EXECUTE flights_by_class('Business');

DEALLOCATE flights_by_class;

EXPLAIN
SELECT ticket_no, flight_id, amount
FROM bookings.ticket_flights
WHERE fare_conditions = 'Business'
ORDER BY amount DESC
LIMIT 10;
*/

/* Result:
   Literal Business estimated 844,697 rows, Parallel Seq Scan.
   Generic $1 estimated 2,797,934 rows, Parallel Seq Scan.
*/
