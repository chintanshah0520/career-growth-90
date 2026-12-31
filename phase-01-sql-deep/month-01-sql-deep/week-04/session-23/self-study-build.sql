-- Session 23 self-study questions with answers

-- Q1: Create new slow query, predict problem/fix, run slow/fixed, rows match, score.
-- First attempt invalid: UnitPrice>=20 AND UnitPrice<=50 vs UnitPrice BETWEEN 20 AND 50.
-- BETWEEN means same as >= AND <=, same plan expected.

-- Second attempt SQL Server Northwind:
SELECT o.OrderID,od.ProductID,od.Quantity,od.UnitPrice
FROM dbo.Orders o
JOIN dbo.[Order Details] od ON o.OrderID=od.OrderID
WHERE od.UnitPrice=2 OR (od.Quantity*od.UnitPrice)<200;

-- Predicted problem: missing index, Index Scan.
-- Predicted fix: add index.
CREATE INDEX IX_UnitPrice_Quantity ON dbo.[Order Details](Quantity,UnitPrice);
CREATE INDEX IX_UnitPrice_Quantity ON dbo.[Order Details](Quantity,UnitPrice) INCLUDE(OrderID,ProductID);
-- Result: index did not work.
-- INCLUDE OrderID/ProductID redundant, clustered PK columns already in leaf.
-- Counts: total 2155, UnitPrice=2 11, product<200 683, matching 683.
-- Matching 31.7%, calculation cannot seek plain index, scan stayed.
-- Score prediction: no. Scan can be correct cheapest plan.
DROP INDEX IF EXISTS IX_UnitPrice_Quantity ON dbo.[Order Details];

-- Q2: Cost-based optimizer choosing between what, information used, wrong information effect?
-- Answer: chooses whole plan shape: scan/seek, join type/order, aggregate, sort, parallel.
-- Uses statistics/selectivity, indexes, table/index size, row width, constraints, IO/CPU/memory cost model.
-- Wrong estimate can choose wrong shape, extra loops/lookups/spill, higher IO/CPU/time.
