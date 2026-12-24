-- Session 1B practical queries
-- SQL Server: SSMS, localhost, database Northwind
-- PostgreSQL: pgAdmin/DBeaver or Neon, database Northwind (tables lowercase, underscore names)

-- ============================================================
-- Online (db<>fiddle, PostgreSQL)
-- ============================================================
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM orders WHERE customer_id = 'ALFKI';

-- ============================================================
-- SQL Server 1: Germany query with Ctrl+M (actual plan)
-- Clustered Index Scan 58% + Sort 42%, 122 rows, estimated = actual
-- ============================================================
SELECT OrderID, OrderDate, ShipCountry
FROM Orders
WHERE ShipCountry = 'Germany'
ORDER BY OrderDate DESC;

-- ============================================================
-- SQL Server 2: same query with STATISTICS IO/TIME (Messages tab)
-- Orders: scan count 1, logical reads 22, physical reads 0
-- CPU time 0 ms, elapsed time 178 ms
-- ============================================================
SET STATISTICS IO ON; SET STATISTICS TIME ON;
SELECT OrderID, OrderDate, ShipCountry
FROM Orders
WHERE ShipCountry = 'Germany'
ORDER BY OrderDate DESC;
SET STATISTICS IO OFF; SET STATISTICS TIME OFF;

-- ============================================================
-- SQL Server 3: break the index with a function (Ctrl+M)
-- Plan: Clustered Index Scan (whole table) — no seek possible through UPPER()
-- No warning triangle, no missing-index hint (index exists, table small)
-- ============================================================
SELECT * FROM Orders WHERE UPPER(CustomerID) = 'ALFKI';

-- ============================================================
-- SQL Server 4: same query without the function (Ctrl+M)
-- Plan: Index Seek (NonClustered) [CustomerID] + Key Lookup (Clustered)
--       [PK_Orders] + Nested Loops, 6 rows
-- ============================================================
SELECT * FROM Orders WHERE CustomerID = 'ALFKI';

-- ============================================================
-- SQL Server 5: London query (Ctrl+M)
-- Scan [Customers] 19% -> Sort 44% -> Nested Loops + Index Seek
-- [Orders].[CustomerID] 36% (46 of 56 rows) -> Stream Aggregate -> 6 rows
-- Warning triangle on SELECT: memory grant detected (excessive memory grant)
-- ============================================================
SELECT c.CompanyName, COUNT(*) AS OrderCount
FROM Customers c
JOIN Orders o ON o.CustomerID = c.CustomerID
WHERE c.City = 'London'
GROUP BY c.CompanyName;

-- ============================================================
-- Alias rule, SQL Server: first FAILS, second WORKS
-- WHERE runs before SELECT (alias does not exist yet);
-- ORDER BY runs after SELECT (alias exists)
-- ============================================================
SELECT CompanyName AS CustomerName FROM Customers WHERE CustomerName = 'Alfreds Futterkiste';
-- Error: Invalid column name 'CustomerName'

SELECT CompanyName AS CustomerName FROM Customers ORDER BY CustomerName;

-- ============================================================
-- PostgreSQL: London query, EXPLAIN then EXPLAIN (ANALYZE, BUFFERS)
-- HashAggregate cost 28.07..28.13 rows 6; Hash Join est 55 / actual 46;
-- Seq Scan orders 830; Seq Scan customers 6 kept, 85 removed by filter;
-- Buffers shared read=16 (cold cache); Planning 12.957 ms, Execution 4.996 ms
-- ============================================================
EXPLAIN
SELECT c.company_name, COUNT(*) AS order_count
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
WHERE c.city = 'London'
GROUP BY c.company_name;

EXPLAIN (ANALYZE, BUFFERS)
SELECT c.company_name, COUNT(*) AS order_count
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
WHERE c.city = 'London'
GROUP BY c.company_name;

-- ============================================================
-- Alias rule, PostgreSQL: first FAILS, second WORKS
-- ============================================================
SELECT company_name AS customer_name FROM customers WHERE customer_name = 'Alfreds Futterkiste';
-- Error: column "customer_name" does not exist

SELECT company_name AS customer_name FROM customers ORDER BY customer_name;
