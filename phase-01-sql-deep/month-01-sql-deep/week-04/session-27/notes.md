# Session 27 — Phase 1 capstone mixed drill
Plan date: Sun 3 Jan 2027
Started: Fri 1 Jan 2027 evening
Finished work: Sat 2 Jan 2027 early

## Task 1 SQL Server Northwind
Query Germany OrderID, OrderDate, ShipCountry.
Before Index Scan. Created IX_ShipCountry ON Orders(ShipCountry) INCLUDE(OrderDate).
After Index Seek, same rows. Covering: ShipCountry key, OrderDate INCLUDE, OrderID clustered key.

## Task 2 PostgreSQL Northwind
VINET customer_id, order_date, freight.
Index Only Scan idx_orders_customer_id, Heap Fetches 0, 5 rows, execution 1.570 ms.
Already covered. Wider design only, not created:
idx_orders_customer_id_new ON orders(customer_id)
INCLUDE(order_date, freight, ship_country, required_date).

## Task 3 SQL Server Northwind
RANK freight inside customer, 830 rows.
ALFKI top: 10835 1998-01-15 69.53 rank1; 10692 61.02 rank2; 10952 40.42 rank3.
First bug rn not output, fixed.

## Task 4 SQL Server Northwind
Monthly running total, 23 rows.
1996-07 month 27861.8949737549 running 27861.8949737549
1996-08 month 25485.2749700546 running 53347.1699438095
1996-09 month 26381.3999729156 running 79728.5699167252
1998-05 month 18333.6305427551 running 1265793.03961849
Stuck first: DISTINCT/OrderID repeated monthly total, month value missing, running order wrong.

## Task 5 PostgreSQL blocking
A open UPDATE product 1. B UPDATE same row waits. C SELECT runs, old committed value, MVCC.
SQL Server Read Committed reader can wait. Engine matters.

## Task 6 PostgreSQL plan
Sort cost35.85..36.07 actual1.138..1.144 loops1.
Child Finalize HashAggregate, Hash Join, Partial HashAggregate, Seq orders830, Seq customers91.
Sort total includes child work. Estimates exact 89/89. Execution1.290ms. Plan healthy, index not missing.

## Chinook PostgreSQL
Rank invoices inside customer, 412 rows.
Customer1 top invoice327 total13.86 rank1; 382 8.91 rank2; 143 5.94 rank3.
First bug global rank, fixed PARTITION BY customer_id.

## Gaps brush-up
- CTE one row per month GROUP BY, window after.
- Window ORDER BY year+month, final ORDER BY year+month.
- Month name is not month value, alphabetical order wrong.
- PostgreSQL reader MVCC vs SQL Server reader wait.
- Top plan node total includes child work, loops1 not none.
- RANK inside group needs PARTITION BY.

## Shutdown note
Done Tasks1-6, Chinook, self-study rewrites Task4+Task6.
Next Session28 monthly brush-up.
Stuck list above.
