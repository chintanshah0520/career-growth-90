# SQL Server vs PostgreSQL — cheat sheet

## Names (Northwind)
- SQL Server: Orders, CustomerID, OrderDate, ShipCountry (joined names)
- PostgreSQL: orders, customer_id, order_date, ship_country (underscore, lowercase)

## Plans
- SQL Server: Ctrl+M actual plan, Ctrl+L estimated; cost % is relative to batch
- PostgreSQL: EXPLAIN (ANALYZE, BUFFERS); cost is arbitrary units, not ms
- SQL Server reads: SET STATISTICS IO ON (logical reads)
- PostgreSQL reads: Buffers shared hit/read; Heap Fetches 0 = index-only proof
- Data flows right-to-left in a plan diagram; arrow thickness = rows
- No bad operators — only wrong shape for that data size/selectivity

## Indexes
- Both: INCLUDE columns are not ordered; only key columns give sort order
- SQL Server: clustered key is carried in every nonclustered index (no INCLUDE needed for it)
- PostgreSQL: no clustered index; INCLUDE order_id explicitly to cover it
- Duplicate index: optimizer picks one; the other only charges write cost
  (measured: 5,000+ logical reads vs 20 updating indexed column, SQL Server;
  Buffers hit 4753 vs 2038, PostgreSQL)
- Function on column (UPPER, YEAR) blocks seek; use range/plain column
- Index helps only when query needs few rows: selectivity first

## Statistics
- SQL Server: UPDATE STATISTICS; plan cache may hide it, OPTION (RECOMPILE) shows new estimate
- PostgreSQL: ANALYZE
- Stale proof: estimate 122 vs actual 199 after 77-row update, exact after refresh (both engines)
- Estimated vs actual rows mismatch = first clue statistics/estimate are wrong

## Joins
- Merge Join: inputs sorted on join key
- Hash Match/Hash Join: unsorted or large inputs; destroys order, Sort needed after
- Nested Loops: few outer rows, seeks inside (one seek per row — reads add up)

## Query Store (SQL Server)
- Black box recorder in the database: query, every plan, runtime stats; survives restarts
- Sort by total work (executions x reads), not single duration; durations stored in microseconds
- Plan regression: force good plan with sp_query_store_force_plan; unforce to release
- SSMS: Top Resource Consuming, Regressed, High Variation (parameter sniffing) reports
- PostgreSQL equivalent for workload: pg_stat_statements (needs shared_preload_libraries)

## Slow query checklist
1. Check plan  2. Data change  3. Statistics  4. Index change  5. Table structure change

## Interview brush-up (say it in one line each)
- Clustered vs nonclustered: clustered = data itself in key order, one per table; nonclustered = separate structure pointing to clustered key.
- Covering index: key for seek + INCLUDE for output columns, no lookup.
- Sargable: filter written so an index can seek — no function on the column, range instead of YEAR()/UPPER().
- Selectivity: index wins when few rows; scan wins when most of the table is needed.
- Statistics: histogram the optimizer uses to estimate rows; stale stats = wrong estimate = wrong plan.
- Parameter sniffing: plan compiled for one parameter value, reused badly for another; check Query Store high variation.
- Plan regression: same query, new worse plan after stats/restart; Query Store compare + force.
- Logical reads: pages read from cache/disk — the honest cost number, better than elapsed time.
- Estimated vs actual rows: compare in actual plan; big gap points at statistics or cardinality estimate.
- Write cost: every INSERT/DELETE maintains every index; UPDATE maintains indexes containing changed columns.
