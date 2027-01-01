# Session 24 — Project 2 finish reporting pack
Date: Thu 31 Dec 2026

## Report 4 products never ordered
SQL Server Northwind: LEFT JOIN and NOT EXISTS both 0 rows.
LEFT JOIN plan: Filter 5% -> Merge Join 46% -> Clustered Index Scan 15% / Index Scan 35%.
NOT EXISTS plan: Merge Join 32% -> Clustered Index Scan 18% / Stream Aggregate 6% -> Index Scan 43%.
PostgreSQL Northwind: both 0 rows, Nested Loop Anti Join, Seq Scan products 77 rows, Index Only Scan idx_order_details_product_id loops 77, Heap Fetches 0.
Execution: LEFT JOIN 0.977 ms, NOT EXISTS 0.268 ms.
Lesson: every product ordered at least once. PostgreSQL rewrote both anti-join forms same plan.

## Report 5 monthly running total
CTE monthly makes one row per month. Window SUM(month_value) OVER (ORDER BY order_year, order_month) makes running total.
SQL Server first rows: 1996-07 27861.89 running 27861.89; 1996-08 25485.27 running 53347.17; 1996-09 26381.40 running 79728.57.
Last row: 1998-05 18333.63 running 1265793.04.
PostgreSQL same rows, tiny floating-point difference.
Plan reading: CTE name usually not shown. Aggregate makes monthly rows. SQL Server Segment/Sequence Project/Sort do window work. PostgreSQL WindowAgg node is window work.

## Self-study Report 6
Top customer per ShipCountry, RANK in CTE, rank 1. Both engines 21 rows.
First rows: Argentina OCEAN 3460.20; Austria ERNSH 104874.98; Belgium SUPRD 24088.78.
First attempt missed Discount. Fixed formula Quantity * UnitPrice * (1 - Discount).
Hand-check Austria: ERNSH 104874.98 top, PICCO 23128.86 second, both engines.

## Shutdown note
Done: Reports 4, 5, 6 both engines, Austria hand-check.
Stuck: finding CTE/window parts in SQL Server plan, now Segment/Sequence Project.
Next: save files, README, commit, push, Done.
