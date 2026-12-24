# SQL Server vs PostgreSQL — Cheat Sheet

## Week 1 (Sessions 1-7): Plans, Indexes, Statistics, Joins

### Names (Northwind)
- SQL Server: Orders, CustomerID, OrderDate, ShipCountry (joined names), [Order Details] with space.
- PostgreSQL: orders, customer_id, order_date, ship_country (underscore, lowercase), order_details.

### Plans
- SQL Server: Ctrl+M actual plan, Ctrl+L estimated; cost % relative to batch.
- PostgreSQL: EXPLAIN (ANALYZE, BUFFERS); cost arbitrary units, not ms.
- SQL reads: SET STATISTICS IO ON, logical reads. PG: Buffers shared hit/read; Heap Fetches 0 = index-only proof.
- Data flows right-to-left; arrow thickness = rows. No bad operators, only wrong shape for data size/selectivity.
- Germany 122 rows: clustered scan + sort. London PG hash join 46 rows. Silent bug lesson: ship_country vs city filter, check column meaning.

### Indexes
- INCLUDE not ordered; only key columns give sort order.
- SQL clustered key carried in every nonclustered index. PG no clustered; INCLUDE id explicitly to cover.
- Duplicate index: optimizer picks one, other charges write cost. Measured SQL 5,000+ vs 20 reads updating indexed column; PG Buffers 4753 vs 2038.
- Function on column blocks seek; range/plain column instead.
- Selectivity first: 1997 filter 408/830 = 49%, seq scan correct before and after index. Few rows seek, most rows scan.
- Covering design: key = filter/order columns, INCLUDE = output columns, no lookup. ProductID 31: SQL seek reads 11, PG Index Only Heap Fetches 0.
- Clustered choice: identity/order column; nonclustered for lookup column (Shipments: clustered ShipmentID, nonclustered OrderID).

### Statistics
- SQL UPDATE STATISTICS, plan cache may hide, OPTION (RECOMPILE). PG ANALYZE.
- Stale proof: estimate 122 vs actual 199 after 77-row update, exact after refresh both engines.
- Estimated vs actual mismatch = first clue statistics wrong.

### Joins
- Merge: inputs sorted on join key (France 1997 SQL Merge reads 6/5).
- Hash: unsorted/large inputs, destroys order, Sort after (PG France Hash seq scans).
- Nested Loops: few outer rows, one seek per row, reads add up (Project 1 Customers 144 seeks).

### Query Store / pg_stat_statements
- Query Store: query + every plan + runtime stats in DB, survives restart. Sort executions x reads, durations microseconds.
- Plan regression: sp_query_store_force_plan / unforce. Reports Top Resource, Regressed, High Variation.
- PG pg_stat_statements needs shared_preload_libraries; local empty = error 55000, Neon already enabled.

### Slow query checklist
1 Plan 2 Data change 3 Statistics 4 Index change 5 Table structure.

### Week 1 interview lines
- Clustered = data in key order, one per table; nonclustered = separate, points to clustered key.
- Covering: key seek + INCLUDE output, no lookup. Sargable: no function on column.
- Parameter sniffing: plan compiled one value, reused badly another.
- Logical reads honest cost, better than elapsed time.
- Write cost: INSERT/DELETE maintain every index; UPDATE indexes with changed columns.

## Week 2 (Sessions 8-14): Sargable, Windows, CTE, Transactions, Project 1

### Sargable proof
- YEAR(OrderDate)=1997 vs range: same scan 408 rows 49%. Function matters only when selective.
- June filter scan stayed: ShipCountry lookups cost. Germany SQL Merge Join; PG Hash Join 122 rows 0.729ms Buffers 16.
- DATEDIFF rewrite boundary > not >=; PG 535 rows scan estimate 277.

### Window functions
- Keeps all rows; GROUP BY collapses. Window 77 rows vs GROUP BY 8 proof.
- Running total: SUM(Freight) OVER (PARTITION BY CustomerID ORDER BY OrderDate, OrderID ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW).
- ORDER BY in OVER = running; remove = partition average/total every row (Q2 bug).
- Default frame RANGE: peers same OrderDate share total step. ROWS physical row-by-row. Explicit ROWS + tie-breaker.
- RANK ties share + skip; DENSE_RANK share no skip; ROW_NUMBER unique. Freight rank Q1, product category rank P1.
- Window after WHERE/GROUP BY/HAVING; filter result via CTE wrapper.
- Self-join total square growth; window one pass + sort.

### CTE
- Named step, same plan as nested normally. Changes: recursive, reused (SQL recompute each use, PG MATERIALIZED once), data-modifying.
- Above average: CTE totals, WHERE total > (SELECT AVG(total) FROM cte). R2 countries freight.
- Bugs proved: AVG(Quantity) vs AVG(Total); integer AVG use *1.0 / ::numeric; GROUP BY only CustomerID for per-customer average; RANK rn=1 keeps ties, best-year 13 rows lesson.
- HAVING after GROUP BY (freight >1000, 14 countries, HashAggregate+Seq Scan 830); WHERE before. ORDER BY DESC biggest first.

### Project 1 final
- Before scans+hash+sort 2,155 rows reads 5/22/11. Failed: RequiredDate INCLUDE, OrderDate+RequiredDate, hash destroys order.
- Fix selective April 1998 + ix_orders_required_cover(RequiredDate) INCLUDE(OrderDate,Freight,ShipName,CustomerID): seeks 178 rows reads Orders1/Customers144/Details145.
- Fix2 ix_od_cover ON [Order Details](OrderID) INCLUDE(Quantity): reads 145->144, cost 54%->45%.
- Lessons selectivity first; INCLUDE not ordered.

### Index whole definition
- IX_Orders_CustomerID (CustomerID) INCLUDE(OrderDate,Freight): seek, no lookup, Sort stays.
- (CustomerID,OrderDate) key both: seek + order, no Sort/lookup. Equality first, order/range second.
- Whole definition = name, table, key order, INCLUDE, clustered/nonclustered/unique. SQL sys.index_columns join; PG pg_indexes indexdef.
- PG orders: orders_pkey(order_id) unique; idx_orders_order_date(order_date); idx_orders_customer_id(customer_id) INCLUDE(order_date,freight).

### Transactions summary (full: transactions.md)
- Blocking writer waits; deadlock cycle victim rollback retry.
- PG reader old committed no wait MVCC; SQL Read Committed reader waits.
- Dirty/nonrepeatable/phantom; dashboard Read Committed, transfer Serializable, same total Repeatable/Snapshot.
- FOR UPDATE/UPDLOCK read-decide-update only; direct UPDATE automatic X lock better.
- SKIP LOCKED/READPAST job queue.

### Week 2 interview lines
- ROWS counts rows, RANGE compares values, peers together.
- CTE readability, optimizer sees through it, materialization exception.
- INCLUDE covering not ordering; composite key equality then sort column.
- MVCC readers never block writers; writer-writer same row waits.
- Deadlock needs cycle; victim retry in app, prevention same access order.
