# Project 1 — Fix attempts and improvement

Engine: SQL Server, database Northwind (SSMS, actual plan Ctrl+M)
Date: Fri 18 Dec 2026

## Prediction
Index on RequiredDate with INCLUDE (OrderDate, Freight, ShipName) will help a lot:
seek instead of scan, and remove the Sort because OrderDate is in the INCLUDE.

## Fix attempt 1
CREATE NONCLUSTERED INDEX ix_requireddate
ON Orders(RequiredDate) INCLUDE (OrderDate, Freight, ShipName);

Result: NO CHANGE. Same plan, same reads (Customers 5, Orders 22, Order Details 11).
Why: the filter keeps almost all rows, so the optimizer keeps the scan.
INCLUDE columns do not provide sort order — only key columns are ordered.

## Fix attempt 2
DROP INDEX ix_requireddate ON Orders;

CREATE NONCLUSTERED INDEX ix_orderdate_requireddate
ON Orders(OrderDate, RequiredDate) INCLUDE (Freight, ShipName);

Result: STILL NO CHANGE. Same plan, same reads.
Why: OrderDate as first key gives ordered Orders rows, but Hash Match joins
destroy that order, so the Sort is still needed after the join. And returning
almost all rows still makes the scan cheapest.

## Narrowed filter test
SELECT o.OrderDate, o.Freight, o.ShipName, c.ContactName, od.Quantity
FROM Orders o
JOIN Customers c ON o.CustomerID = c.CustomerID
JOIN [Order Details] od ON o.OrderID = od.OrderID
WHERE o.RequiredDate > '1998-04-01'
ORDER BY o.OrderDate;

Result: 389 rows, Sort stays, reads stay the same. One date bound still
leaves too many rows; scans + hash joins still win on an 830-row table.

## Improvement: selective range + covering index
CREATE NONCLUSTERED INDEX ix_orders_required_cover
ON Orders(RequiredDate) INCLUDE (OrderDate, Freight, ShipName, CustomerID);

SELECT o.OrderDate, o.Freight, o.ShipName, c.ContactName, od.Quantity
FROM Orders o
JOIN Customers c ON o.CustomerID = c.CustomerID
JOIN [Order Details] od ON o.OrderID = od.OrderID
WHERE o.RequiredDate >= '1998-04-01' AND o.RequiredDate < '1998-05-01'
ORDER BY o.OrderDate;

Result: ALL SEEKS. Rows returned: 178. Logical reads: Orders 1,
Customers 144, Order Details 145. Index Seek on ix_orders_required_cover for
the one-month slice, Nested Loops seeks into Customers (PK) and Order
Details (clustered PK) — one seek per row, so Customers/Order Details reads
are high per seek count even though each seek is cheap. Orders reads dropped
22 -> 1 because the covering index answered the Orders side alone.
Sort location changed compared with the one-bound version: with few rows the
optimizer places the Sort where it is cheapest for the new plan shape
(sort early on small input vs sort late after hash join).

## Helped / did not help
- Index alone on the original report: did NOT help — reads unchanged at 5/22/11, plan unchanged. The number proves it.
- Selective from-to range + covering index: HELPED — plan changed from all scans + hash joins to all seeks.
- Lesson: an index helps when the query needs few rows. Selectivity first, covering index second. On 830 rows the scan is already cheap; these designs matter at larger scale.
