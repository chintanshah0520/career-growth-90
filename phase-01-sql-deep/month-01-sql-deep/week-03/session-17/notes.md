# Session 17 — Parameter Sniffing, a Safe Approach
Date: Thu 24 Dec 2026 (worked 25–26 Dec 2026)

## Reading
Microsoft Learn — Identify query performance issues, parameter sensitive plan (PSP) problems section:
https://learn.microsoft.com/en-us/azure/azure-sql/database/identify-query-performance-issues

## Idea
First parameter value compiles the plan. Cached plan is reused for later values.
Small-value plan can be bad for big value. Big-value plan can waste work for small value.
This is parameter sniffing / parameter-sensitive plan problem.

## Practical 1 — Small and big Northwind customers
SQL Server and PostgreSQL counts gave same ends:
- Smallest: CENTC 1 order, GROSR 2, LAZYK 2, BOLID 3, CONSH 3.
- Biggest: SAVEA 31 orders, ERNSH 30, QUICK 28, FOLKO 19, HUNGO 19.

## Practical 2 — SQL Server procedure, Northwind
Procedure: dbo.usp_OrdersByCustomer @CustomerID nchar(5)
Selects OrderID, OrderDate, Freight, ShipCountry from dbo.Orders
where CustomerID = @CustomerID, ordered by OrderDate.

Existing relevant indexes:
- Clustered unique PRIMARY KEY on dbo.Orders (OrderID).
- Nonclustered IX_Orders_CustomerID on dbo.Orders (CustomerID) INCLUDE (OrderDate, Freight).
- Nonclustered ix_orders_required_cover on dbo.Orders (RequiredDate) INCLUDE (OrderDate, Freight, ShipName, CustomerID).

Results:
- CENTC first: estimated 1, actual 1, Nested Loops + Index Seek + Key Lookup, reads 4.
- SAVEA cached: estimated 1, actual 31, Nested Loops + Index Seek + Key Lookup, reads 64.
- SAVEA WITH RECOMPILE: estimated 31, actual 31, Index Scan + Sort, reads 22.

Lesson: seek + lookup is cheap for 1 row, expensive repeated 31 times.
RECOMPILE buys a plan for the actual value, costs compile CPU every execution.

Setup error seen: Msg 217 nesting level exceeded because procedure definition and EXEC were in same batch, so EXEC became part of procedure and it called itself.
Fix: DROP PROCEDURE, GO, CREATE PROCEDURE, GO, then EXEC.

## Practical 3 — PostgreSQL literal vs prepared, Northwind
Indexes:
- orders_pkey on orders (order_id), unique btree.
- idx_orders_order_date on orders (order_date).
- idx_orders_customer_id on orders (customer_id) INCLUDE (order_date, freight).

Results:
- Literal ALFKI: estimated 6, actual 6, Bitmap Index Scan on idx_orders_customer_id + Bitmap Heap Scan + Sort, execution 5.113 ms.
- Prepared custom plan: estimated 6, same shape, customer_id = 'ALFKI' known.
- Prepared generic plan after repeated EXECUTEs: estimated 9, same shape, customer_id = $1 unknown.

Lesson: PostgreSQL custom plan uses the actual value. Generic plan uses an average estimate and is reused only if planner expects it to be cheaper overall.

## Practical 4A — AdventureWorks big table, SQL Server
AdventureWorks confirmed loaded.
Table: Sales.SalesOrderHeader(SalesOrderID, CustomerID, TerritoryID, OrderDate, TotalDue).

Results:
- Small customer: estimated 3, actual 1, Seek, reads 5.
- Big customer cached: estimated 3, actual 28, Seek, reads 86.
- Big customer WITH RECOMPILE: estimated 3, actual 28, Seek, reads 86.

Lesson: RECOMPILE does not always change the plan. If fresh plan still chooses seek + lookups, covering index design is the stronger fix.

## Practical 4B — Bookings big table, PostgreSQL
Bookings confirmed loaded.
Table: bookings.ticket_flights(ticket_no, flight_id, fare_conditions, amount).
Fare values: Economy, Comfort, Business.

Results:
- Literal Business: estimated 844,697 rows, Parallel Seq Scan + Sort + Limit 10.
- Generic prepared $1: estimated 2,797,934 rows, Parallel Seq Scan + Gather Merge + Sort + Limit 10.

Lesson: generic estimate was about 3.3 times the Business estimate. Same scan shape because no useful index on fare_conditions was available to change the plan.

## Safe fixes and costs
1. OPTION (RECOMPILE) / WITH RECOMPILE: fresh plan per value. Cost: compile CPU every run, no cache reuse.
2. Covering index for both small and big values:
   CREATE INDEX IX_Orders_CustomerID_OrderDate_Cover
   ON dbo.Orders (CustomerID, OrderDate)
   INCLUDE (Freight, ShipCountry);
   OrderID is carried as clustered key. Cost: storage and slower writes; check replacing older IX_Orders_CustomerID instead of keeping both.
3. Other production options to know: OPTIMIZE FOR a typical value, OPTIMIZE FOR UNKNOWN, Query Store plan forcing, parameter sensitive plan optimization where available. Each trades flexibility, maintenance, or version dependence.

## Mistakes corrected
- First Q1 attempt blamed statistics not being updated. Correction: CENTC estimate 1 was correct; SAVEA reused cached CENTC plan. Statistics update does not fix cached-plan reuse.
- First Q2 attempt said clearing cache would not include index and would not recompile. Correction: indexes stay; next execution recompiles.

## Shutdown note
Finished: Practicals 1–4, Q1 and Q2.
Pending: save files to GitHub and confirm Done.
Decision: use RECOMPILE only where compile cost is acceptable; prefer covering index when one plan must serve uneven values.
