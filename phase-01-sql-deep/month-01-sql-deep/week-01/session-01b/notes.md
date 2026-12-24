# Session 1B — Reading plan details: every number on the plan, both engines
Date: Thu 10 Dec 2026 (session scheduled Tue 8 Dec 2026)

## SQL Server — Germany query plan numbers
Query: orders shipped to Germany, newest first. 122 rows.
- Clustered Index Scan: Cost 58%. Estimated I/O Cost 0.0171991, Estimated CPU Cost 0.00107,
  Estimated Operator Cost 0.0182691, Estimated Subtree Cost 0.0182691.
  Estimated rows 122, Actual rows 122.
- Sort: Cost 42%. Estimated I/O Cost 0.0112613, Estimated CPU Cost 0.0014191,
  Estimated Operator Cost 0.0130787, Estimated Subtree Cost 0.0313478.
  Estimated rows 122, Actual rows 122.
- SELECT: Cost 0%, all own costs 0, Subtree Cost 0.0313478, Actual rows 0.
  The SELECT operator is only the output marker; it does no work itself.
- Check: scan subtree 0.0182691 + sort operator 0.0130787 = 0.0313478 (sort subtree).
  Subtree cost = the operator plus everything below it.
- "Cost: NN%" under an operator = its share of the query's estimated cost.
  Biggest % = where the engine thinks the work is.
- Estimated rows = Actual rows (122 = 122): the statistics knew the answer.

## SQL Server — SET STATISTICS IO / TIME (Messages tab)
- Parse and compile time: CPU 0 ms, elapsed 0 ms (plan already in cache).
- Table 'Worktable': scan count 0, logical reads 0. Internal scratch space for the
  Sort; all zeros = the sort fit in memory, nothing written to tempdb.
- Table 'Orders': scan count 1, logical reads 22, physical reads 0.
  - Scan count = how many times the table/index was started.
  - Logical reads = pages read from memory. All 830 orders live on 22 pages.
    This is THE number to compare before/after adding an index.
  - Physical reads = pages that had to come from disk. 0 = warm cache,
    everything already in memory. Timing alone can lie; logical reads don't.
- CPU time 0 ms, elapsed time 178 ms. CPU = processor work (< 1 ms here).
  Elapsed = wall-clock. Elapsed >> CPU = time spent waiting / returning rows
  to the SSMS grid, not computing.

## Ctrl+L vs Ctrl+M
- Ctrl+L (estimated plan): compiles every statement and draws a plan for each,
  but runs NOTHING. No results, no Actual Number of Rows. Safe on DELETE/UPDATE.
- Ctrl+M (actual plan): the batch really runs, plan is measured during execution.
  Only statements doing query work (the SELECT) get a plan diagram;
  SET lines are just switches.
- One line: Ctrl+L = the engine's prediction; Ctrl+M = the measured truth.

## Function on a column breaks the index seek
- `WHERE UPPER(CustomerID) = 'ALFKI'` -> Clustered Index Scan (whole table),
  even though Orders has an index on CustomerID. The function means the engine
  cannot jump straight to 'ALFKI' in the index; it must test every row.
- `WHERE CustomerID = 'ALFKI'` -> Index Seek (NonClustered) on CustomerID
  + Key Lookup (Clustered) on PK_Orders + Nested Loops. 6 rows.
  The CustomerID index holds only CustomerID + OrderID, so each of the 6 rows
  needs a Key Lookup back to the main table for the other columns (SELECT *).
- No warning triangle and no green missing-index hint in either query:
  the index already exists and the table is small. The hint/triangle are real
  plan features that appear in other situations.

## SQL Server — London query plan (and the warning triangle found)
Plan reads right to left:
- Clustered Index Scan [Customers] 19%: read all customers, kept 6 in London.
- Sort 44% (biggest cost): sorted the 6 so they arrive in group order.
- Nested Loops + Index Seek [Orders].[CustomerID] 36%: for each of the 6
  customers, seek Orders by CustomerID. 46 of 56 (82%) = estimated 56 order
  rows, actually found 46. Close estimate.
- Stream Aggregate: rows arrive already sorted, so it counts each group as it
  flows past. 6 rows out.
- Compute Scalar: calculates the COUNT(*) value.
- Warning triangle on the SELECT operator: memory grant detected
  (excessive memory grant). Before running, SQL Server reserves memory for
  Sort/Hash operators based on estimated rows — that reservation is the grant.
  SSMS warns when the grant is large vs total server memory or vs what was used.
  Harmless here (tiny query, small laptop memory). In production, big grants
  are reserved memory other queries cannot use, so new queries queue waiting
  for memory before they can start.

## PostgreSQL — London query EXPLAIN (ANALYZE, BUFFERS)
- Seq Scan on customers: cost 0.00..3.14, rows est 6 / actual 6, width 26.
  Filter city = 'London', Rows Removed by Filter: 85.
- Hash: Buckets 1024, Batches 1, Memory Usage 9kB. Batches 1 = fit in memory.
- Seq Scan on orders: cost 0.00..22.30, rows 830/830, width 6.
  Most expensive scan in the plan.
- Hash Join: cost 3.21..27.79, rows est 55 / actual 46. Startup cost = work
  before the first row can come out (building the hash).
- HashAggregate: cost 28.07..28.13, rows 6, width 28, Batches 1, Memory 32kB.
- Top cost 28.13 is NOT milliseconds — cost is an arbitrary unit the planner
  compares plans with. Real time is in actual time.
- Buffers: shared read=16 — pages came FROM DISK this time (cold cache).
  In Session 1 it was shared hit (memory). Same plan, slower clock.
  Buffers matters more than time when comparing runs.
- Planning Time 12.957 ms > Execution Time 4.996 ms: choosing the plan took
  longer than running it (planner read statistics/catalog from disk:
  Planning Buffers hit=107 read=13). Warm runs plan in a fraction of a ms.
- All loops=1, so no time x loops multiplication needed this time.
- width = estimated average bytes of one row out of the node.
- actual time is PER LOOP: a node's true total = actual total time x loops.

## How the engine reads your query (logical order)
Written order: SELECT, FROM, WHERE, GROUP BY, HAVING, ORDER BY, LIMIT/TOP.
Engine's logical order (same in SQL Server and PostgreSQL):
FROM (and joins) -> WHERE -> GROUP BY -> HAVING -> SELECT -> ORDER BY -> LIMIT/TOP
- London trace: FROM customers (91) joined to orders -> WHERE city='London'
  leaves 6 customers -> GROUP BY company_name -> SELECT -> 6 rows out.
- Germany trace: FROM Orders (830) -> WHERE ShipCountry='Germany' leaves 122
  -> SELECT 3 columns -> ORDER BY OrderDate DESC sorts the 122.
- Alias rule: a name created with AS in SELECT cannot be used in WHERE
  because WHERE comes before SELECT, but ORDER BY comes after SELECT,
  so the alias works there. (Seen live: "Invalid column name 'CustomerName'"
  in SQL Server; column "customer_name" does not exist in PostgreSQL.)
- WHERE runs early, so rows removed there never reach join/group/sort —
  filtering early is cheap protection. That is the "Rows Removed by Filter" count.
- Logical order is the MEANING, not the mechanics: the optimizer may physically
  reorder work (e.g. join order) if the result stays the same. The plan, not
  the written text, tells you what really happened. Same London query:
  SQL Server chose scan + sort + nested loops + stream aggregate;
  PostgreSQL chose seq scans + hash join + hash aggregate.
- Subquery in a join: the subquery runs its own logical order first
  (FROM -> WHERE -> GROUP BY -> HAVING -> SELECT) and its result acts like a
  table for the outer FROM/JOIN, then the outer WHERE -> GROUP BY -> HAVING ->
  SELECT -> ORDER BY -> LIMIT. ORDER BY inside a subquery means little without
  LIMIT/TOP; LIMIT/TOP inside decides which rows enter the join.
  The optimizer may flatten a simple subquery into the outer query.

## Shutdown note
- Finished: Session 1B practical (both engines) + self-study Q1/Q2 (covered in
  the practical) + Q3 logical steps and alias line.
- Pending: save these 3 files to GitHub (phase-1-sql-deep/session-01b/) and
  reply Done. Session 2 (indexes) is next.
- Decision: none today.
