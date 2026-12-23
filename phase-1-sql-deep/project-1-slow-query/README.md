# Project 1 — Make Northwind slow, then fix it

## 1. The problem
Orders report joining Orders, Customers and Order Details, filtered on
RequiredDate and sorted by OrderDate, on SQL Server Northwind. "Slow" here
means: clustered index scans on all three tables, two Hash Match joins, a
Sort on the full result, 2,155 rows returned, logical reads Customers 5 /
Orders 22 / Order Details 11. RequiredDate had no index, and the filter
`RequiredDate > '1996-07-08'` kept almost all orders.

## 2. The before result
Rows 2,155. Reads 5 / 22 / 11 (total 38). Plan: Clustered Index Scan x3,
Hash Match joins x2, Sort at the end. Highest cost: Hash Match inner join
with Order Details. Full detail in before.md.

## 3. Fixes tried and what happened
- `ix_requireddate (RequiredDate) INCLUDE (OrderDate, Freight, ShipName)`:
  no change. INCLUDE does not give sort order, and the filter was not selective.
- `ix_orderdate_requireddate (OrderDate, RequiredDate) INCLUDE (Freight, ShipName)`:
  still no change. Hash joins destroy input order, so the Sort remained.
- Narrowed one-bound filter `RequiredDate > '1998-04-01'`: 389 rows, Sort
  stayed, reads stayed the same.
- Selective from-to range (one month) + covering index
  `ix_orders_required_cover (RequiredDate) INCLUDE (OrderDate, Freight, ShipName, CustomerID)`:
  all seeks, 178 rows, reads Orders 1 / Customers 144 / Order Details 145.
  Orders reads dropped 22 -> 1; Customers/Order Details reads are one seek
  per row. Full detail in fix-1.md.

## 4. One decision + why
Decision: keep the covering index design and report on a bounded date range
instead of an open-ended filter. Why: an index only helps when the query
needs few rows — selectivity first, covering index second. On Northwind's
830 orders the scan is already cheap, so the honest proof is the plan shape
change (scans + hash joins to all seeks), which is what would matter at
larger scale.

## 5. Fix 2 and final after result
- Covering index `ix_od_cover ON [Order Details](OrderID) INCLUDE (Quantity)`:
  Order Details reads 145 -> 144, cost 54% -> 45%.
- Final run Session 13: reads same, no change.
  178 rows, all seeks, reads Orders 1 / Customers 144 / Order Details 144.
  Full detail in after.md.

## 6. Lessons
1. Selectivity first, covering index second.
2. INCLUDE columns are not ordered; only key columns give sort order.
