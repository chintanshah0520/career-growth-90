# Session 23 — Slow-query hunt drill + cost-based thinking
Plan date: Wed 30 Dec 2026
Worked: Wed 30 Dec 2026 late to Thu 31 Dec 2026 early

## Part 1 SQL Server Northwind
- Hunt 1 YEAR(OrderDate)=1997 vs range: Index Scan both, before estimated 410 actual 408, after 408/408. Rows match, 49% selectivity scan wins.
- Hunt 2 Germany SELECT * vs needed columns: both 122 rows, Index Scan 58%, no Lookup, Sort yes. Clustered scan already has columns.
- Hunt 3 join YEAR vs range: reported same both. Rows/join type not reported.

## Part 2 PostgreSQL Northwind
- Hunt 1 EXTRACT year vs range: Seq Scan both, estimate 4 -> 409, actual 408, execution 0.484 -> 0.248 ms.
- Hunt 2 Germany SELECT * vs needed columns: Bitmap Index Scan idx_orders_ship_country_practice + Bitmap Heap Scan + Sort both, width 90 -> 10, execution 0.339 -> 0.268 ms.
- Hunt 3 join EXTRACT vs range: before Nested Loop, pk_order_details loops 408, buffers hit 1233 read 9, 7.972 ms. After Hash Join, buffers hit 20 read 6, 4.647 ms. Rows 456 both.

## Part 3 PostgreSQL Bookings
- Indexes: flights unique (flight_no,scheduled_departure), flights PK flight_id, ticket_flights PK (ticket_no,flight_id), tickets PK ticket_no.
- Hunt 1 EXTRACT year 2017 vs range: rows 139420 both, estimate 1074 -> 139143, execution 155.908 -> 57.090 ms, warm cache second run.
- Hunt 2 Business SELECT * vs needed columns LIMIT 100: same Parallel Seq Scan + top-N Sort + Gather Merge, width 32 -> 24. Times unfair cold/warm order.
- Hunt 3 join vs CTE filter first: same Parallel Hash Join plan, estimate 844696 actual 859656, hash Batches 8 spill. CTE inlined.

## Part 4 SQL Server AdventureWorks
- Dates in this copy 2022-2025: 2022 1692, 2023 3830, 2024 14244, 2025 11699. Plan year 2013 absent.
- Hunt 1 2024 YEAR slow, range fast. Suggested index OrderDate INCLUDE(TotalDue): Index Seek estimated 14241 actual 14244 cost 97%.
- Hunt 2 ProductID=870: before Compute Scalar x2 + Index Scan, after needed columns Index Scan, missing index both. Covering index (ProductID,UnitPrice DESC) INCLUDE(OrderQty): Index Seek 4688/4688, 0.002s, no Sort/Lookup.
- Hunt 3 join 2024 OrderQty>5: Inner Join both estimated 4813 actual 5192. Before missing Detail (OrderQty) INCLUDE(ProductID) impact 33.547. After missing Header (OrderDate) impact 42.3927.

## Self-study
- Q1 first pair >= AND <= vs BETWEEN same meaning, invalid fix.
- Q1 second SQL Server OR + calculation: UnitPrice=2 OR Quantity*UnitPrice<200. Index (Quantity,UnitPrice) and INCLUDE(OrderID,ProductID) did not work. Counts total 2155, UnitPrice=2 11, product<200 683, matching 683 = 31.7%. Scan stayed, prediction no.
- Q2 optimizer chooses whole plan shape using statistics, indexes, sizes, width, cost model. Wrong information can cause wrong join/access, loops, lookups, spill, IO/CPU/time.

## Shutdown note
Finished: Parts 1-4 hunts, self-study Q1-Q2.
Pending: save/commit/push, Done confirmation, practice index keep/drop decision.
Decision: scan can be correct when selectivity high or calculation cannot seek.
