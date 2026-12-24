-- Week 1 brush-up redo (from blank, notes closed first hour)
-- Worked Sat 19 Dec 2026

-- R1 SQL Server: 39 rows, reads Orders 6 / Customers 5, Merge Join both
-- versions, Sort 39%. YEAR() vs range: no plan change on this data.
SELECT c.CompanyName, o.OrderID, o.OrderDate
FROM Orders o
JOIN Customers c ON o.CustomerID = c.CustomerID
WHERE c.Country = 'France'
  AND YEAR(o.OrderDate) = '1997'
ORDER BY o.OrderID;

SELECT c.CompanyName, o.OrderID, o.OrderDate
FROM Orders o
JOIN Customers c ON o.CustomerID = c.CustomerID
WHERE c.Country = 'France'
  AND o.OrderDate >= '1997-01-01' AND o.OrderDate < '1998-01-01'
ORDER BY o.OrderID;

-- R1 PostgreSQL: 39 rows, Hash Join, Seq Scan both, Execution 6.567 ms.
EXPLAIN (ANALYZE, BUFFERS)
SELECT c.company_name, o.order_id, o.order_date
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE c.country = 'France'
  AND o.order_date >= '1997-01-01' AND o.order_date < '1998-01-01'
ORDER BY o.order_id;

-- Difference: SQL Server Merge Join with index scans; PostgreSQL Hash Join
-- with seq scans (only PK indexes installed).

-- R2 SQL Server: after Index Seek only, no lookup, reads 11.
CREATE NONCLUSTERED INDEX IX_Product_ID
ON [Order Details](ProductID) INCLUDE (Quantity);

SELECT ProductID, OrderID, Quantity
FROM [Order Details]
WHERE ProductID = 31;

-- R2 PostgreSQL: before Seq Scan 51 rows 4.094 ms; after Index Only Scan,
-- Heap Fetches 0, Buffers hit=4 read=2, 0.524 ms.
CREATE INDEX idx_order_details_product_id
ON order_details(product_id) INCLUDE (order_id, quantity);

EXPLAIN (ANALYZE, BUFFERS)
SELECT product_id, order_id, quantity
FROM order_details
WHERE product_id = 31;

-- R3 Shipments: Clustered ShipmentID (unique, inserts append);
-- Nonclustered OrderID (most frequent search). Trade-off: clustered
-- (OrderID, ShipmentID) stores one order's shipments together, but
-- mid-table inserts/page splits, wider key in nonclustered indexes.

-- P1: Clustered Index Scan + Sort, 39 rows, reads 22.
SET STATISTICS IO ON;
SELECT OrderID, OrderDate, Freight
FROM Orders
WHERE ShipCountry = 'France'
  AND OrderDate >= '1997-01-01' AND OrderDate < '1998-01-01'
ORDER BY OrderDate DESC;
SET STATISTICS IO OFF;

-- P2: Seq Scan + Sort, 12 rows, 65 removed, 2.126 ms.
EXPLAIN (ANALYZE, BUFFERS)
SELECT product_name, unit_price
FROM products
WHERE category_id = 2
ORDER BY unit_price DESC;

-- P3: UPPER() blocks seek; fix plain column or expression index.
-- P4 covering index:
CREATE NONCLUSTERED INDEX IX_Orders_CustomerID
ON Orders(CustomerID) INCLUDE (OrderDate);
-- P5: data/index/statistics/table changes + plan change in Query Store.
