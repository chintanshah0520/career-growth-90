# Week 1 brush-up — notes
Date worked: Sat 19 Dec 2026

## Redo R1 (France customers, 1997 orders, both engines)
- SQL Server: 39 rows, reads Orders 6 / Customers 5, Merge Join, Clustered Index Scan Orders, Nonclustered Index Scan Customers, Sort highest cost 39%.
- YEAR(OrderDate) vs date range: both Merge Join, no change. France filter already reduces to 39 rows; date filter is not the bottleneck at this scale. Function on column still blocks seek in principle.
- PostgreSQL: 39 rows, Hash Join, Seq Scan both tables, Sort, Execution 6.567 ms, Planning 32.372 ms.
- Difference: SQL Server indexes feed ordered inputs for Merge Join; PostgreSQL Northwind has only PK indexes, so Hash Join + Seq Scan is cheapest.

## Redo R2 (covering index, ProductID = 31)
- SQL Server: IX_Product_ID ON [Order Details](ProductID) INCLUDE (Quantity). After: Index Seek only, no lookup, reads 11. OrderID needs no INCLUDE — clustered key carried automatically. Before showed scan, not seek (small table).
- PostgreSQL: idx_order_details_product_id ON order_details(product_id) INCLUDE (order_id, quantity). Before Seq Scan 51 rows / 4.094 ms; after Index Only Scan, Heap Fetches 0, Buffers hit=4 read=2, 0.524 ms.

## Redo R3 (Shipments design)
- Clustered: ShipmentID — unique, ever-increasing, inserts append at end.
- Nonclustered: OrderID — most frequent search.
- Trade-off: clustered (OrderID, ShipmentID) stores one order's shipments together, but mid-table inserts/page splits and wider key in every nonclustered index.

## Timed mix (all done, none stuck)
- P1: Clustered Index Scan + Sort, 39 rows, reads 22. ShipCountry has no index.
- P2: Seq Scan + Sort, 12 rows, 65 removed by filter, 2.126 ms.
- P3: UPPER() blocks seek; fix plain column or expression index.
- P4: IX_Orders_CustomerID ON Orders(CustomerID) INCLUDE (OrderDate).
- P5: data/index/statistics/table changes + plan change (Query Store regression, parameter sniffing).

## Cheat sheet
Updated cheat-sheets/sqlserver-vs-postgres.md with proven lines + Query Store + interview brush-up section.

## Export check
No db<>fiddle links this week — laptop only (SSMS + pgAdmin/DBeaver).

## Videos (one new point each, full notes in video-notes.md)
1. Measure before fixing; estimated vs actual rows mismatch points at statistics.
2. T-SQL declarative: plan is the HOW; data flows right-to-left; no bad operators.
3. Query Store black box: sort by total work; plan regression + force plan.

## Shutdown note
- Win: R2 covering index proven both engines (Index Seek no lookup; Index Only Scan Heap Fetches 0).
- Gap: join-type prediction (Merge vs Hash) — next week's warm-up.
- Next session first task: Session 8 reading + practical start.
