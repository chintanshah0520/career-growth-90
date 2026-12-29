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

## Week 3 — Sessions 15-21

### Wait stats and DMVs
- Wait stats answer: where did sessions spend time waiting?
- Ignore background/idle waits first. Look for real user waits: lock waits, IO waits, CPU/scheduler, memory, log write.
- My SQL Server real waits: LCK_M_U 61,185 ms / 3 waits, WRITELOG 49,094 ms / 3,350, LCK_M_X 29,063 ms / 9.
- LCK_M_U/X = lock waiting. WRITELOG = transaction log flush waiting.
- PostgreSQL wait snapshot can return no rows when nothing is waiting at that moment.
- pg_stat_statements shows normalized query text, calls, mean/total time. Local PostgreSQL needs shared_preload_libraries = 'pg_stat_statements' plus restart; Neon already has it.

### Memory grants and cardinality
- Cardinality estimate = optimizer guessed rows before execution.
- Compare estimated vs actual rows operator by operator. Big mismatch means statistics, parameter value, or formula assumption problem.
- Sort/hash may request memory grant based on estimated rows. Too small grant can spill to tempdb/disk. Too large grant wastes memory and can make others wait.
- My proof: SQL Sort/Hash estimated 21 actual 21; PostgreSQL Sort 21/21 quicksort 25kB, HashAggregate batches 1 memory 32kB, no spill.
- Interview line: estimate drives join type, memory grant, parallelism, and index choice.

### Parameter sniffing
- First parameter value compiles plan. Cached plan reused for later values.
- Small value plan: seek + lookup per row. Bad when later value returns many rows.
- My proof: CENTC estimated 1 actual 1 reads 4. SAVEA cached estimated 1 actual 31 reads 64. SAVEA WITH RECOMPILE estimated 31 actual 31 reads 22.
- First checks: parameter values, estimated vs actual rows, then slow value WITH RECOMPILE.
- CPU high is symptom, not proof.
- Clearing cache is temporary. Next first value can cache bad plan again, and recompiles cost CPU.
- Fixes to discuss: covering index, OPTION RECOMPILE for volatile procedure, OPTIMIZE FOR typical value, Query Store plan forcing, separate procedures/branches for small vs large values.
- PostgreSQL prepared statements: custom plan uses actual parameter; generic plan uses average estimate after repeated executions and planner cost comparison.

### Anti-patterns
- Function on indexed column: YEAR(OrderDate)=1996 or EXTRACT(YEAR FROM order_date)=1996. Rewrite range: >= '1996-01-01' AND < '1997-01-01'.
- Range form can seek only when selective enough. 408/830 rows = 49%, scan can still be cheapest.
- Leading wildcard LIKE '%chai%' cannot normal B-tree seek because starting characters unknown. LIKE 'Chai%' starts-with can seek, but meaning changes. True contains needs scan, full-text, or trigram index.
- PostgreSQL LIKE is case-sensitive: 'chai%' returned 0, 'Chai%' returned 1. SQL Server depends collation.
- SELECT * can force Key Lookup / heap fetch and moves extra data. Name needed columns.
- NOT IN with NULL in list/subquery can return 0 rows silently. NOT EXISTS gave 304 rows in my test.
- Implicit conversion can block seek and cause warnings. Check data types both sides.
- Use ISO dates '1996-01-01', not ambiguous '01-01-1996'.

### Index maintenance
- Fragmentation alone does not prove maintenance needed. Check page_count/size, workload, and whether index is used.
- My Northwind IX_Orders_CustomerID: fragmentation 0%, page_count 4. No maintenance.
- AdventureWorks SalesOrderHeader PK: 1.02% fragmentation, 685 pages. Other indexes 0%. No maintenance.
- PostgreSQL REINDEX rebuilds index and can remove bloat. My Northwind index sizes unchanged before/after, so no bloat removed.
- REORGANIZE is lighter/online-friendly; REBUILD creates fresh index and updates statistics, but can block depending edition/options.
- Duplicate indexes cost writes, storage, maintenance. Check usage before dropping.

### Reporting pack, both engines
- Monthly sales: group by year/month, count orders, sum line value Quantity * UnitPrice * (1-Discount).
- SQL Server date parts: YEAR(OrderDate), MONTH(OrderDate). PostgreSQL: EXTRACT(YEAR FROM order_date), EXTRACT(MONTH FROM order_date).
- Top customers: join Customers-Orders-Order Details, group customer, order total DESC, TOP 10 SQL Server / LIMIT 10 PostgreSQL.
- Employee percentage: employee order count * 100.0 / total orders. Cast before division to avoid integer truncation.
- Names differ: SQL Server CustomerID, OrderDate, [Order Details]; PostgreSQL customer_id, order_date, order_details.
- SQL Server BIT stores 0/1. PostgreSQL BOOLEAN stores true/false. PostgreSQL BIT is bit string, different.
- Tiny total differences between engines can be floating-point rounding.

### Olist load lessons
- Import wizard guesses types. Set Allow Nulls true every column.
- Numeric counts/measures use INT, not smallint. Product weight 40425 overflowed smallint.
- IDs and postal/zip prefixes stay text.
- Confirm header row treated as header. SQL Server translation 72 vs PostgreSQL 71 means likely header loaded as data; check/delete.
- PostgreSQL CSV with accents needs UTF8 client/copy encoding.
- Count every table after load and compare expected rows.

### PostgreSQL JSONB
- -> returns JSONB. ->> returns text.
- note->>'channel' = 'web' checks text value.
- note @> '{"channel":"web"}'::jsonb checks containment and can use GIN index.
- note ? 'priority' checks key exists.
- note ?| array['coupon','priority'] checks any listed key exists.
- note ?& array['channel','priority'] checks all listed keys exist.
- ?| and ?& check keys only, not values.
- GIN index on whole JSONB helps containment/key existence. Small table can still Seq Scan: my 5-row order_notes, 2 web rows, Seq Scan despite GIN.
- Expression index helps one repeated key: CREATE INDEX idx_events_type ON events ((payload->>'type'));
- Query expression must match index expression.
- JSONB good for flexible, sparse, changing attributes. Regular filtered/joined/sorted/constrained/reported keys belong in normal columns/table. Space saving is not main reason; JSONB can use more space.
- Bookings proof: tickets with email key in contact_data = 1,601,080.

### Covering index and INCLUDE
- Key columns are ordered and searchable. INCLUDE columns stored in leaf, not ordered.
- INCLUDE removes lookup when query needs those display columns and all other needed columns are in index.
- Example: ix_od_cover(OrderID) INCLUDE(Quantity); leaf also carries ProductID from clustered PK, so OrderID/ProductID/Quantity query covered.
- INCLUDE does not remove Sort unless key order provides required order.

### PostgreSQL locking reminder
- Writer updating row waits for earlier uncommitted writer on same row.
- Plain reader does not wait; reads old committed version under MVCC.
- SQL Server Read Committed reader can wait for writer lock.

### Interview quick lines
- Parameter sniffing: cached plan good for first value, bad for another; prove with estimated vs actual and RECOMPILE.
- Anti-pattern: keep indexed column bare, filter with range; leading wildcard cannot seek.
- Covering index: key for search/order, INCLUDE for display, lookup removed.
- JSONB: ->> text, @> containment GIN, ? key exists, ?| any key, ?& all keys.
- Maintenance: fragmentation plus size plus usage; small/low fragmentation means leave it.

### Video best points — Week 3

#### 1. EXPLAIN vs EXPLAIN ANALYZE — PostgreSQL
Video: https://www.youtube.com/watch?v=GmX8tjT7UcQ

- EXPLAIN = map before driving. Shows planned steps, estimated cost, estimated rows, row width. Query does not run.
- EXPLAIN ANALYZE = drive map with stopwatch. Query really runs. Shows actual time, actual rows, loops, planning time, execution time.
- Best use: compare estimated rows vs actual rows at each node.
  - Close estimate: planner understood data.
  - Big mismatch: statistics, parameter value, correlation, or filter assumption may be wrong.
  - Wrong estimate can cause wrong join type, wrong index choice, bad memory grant, spill.
- Read plan inside-out / bottom-up. Deepest indented nodes produce rows first; parent nodes consume those rows.
- cost is planner units, not milliseconds. Do not read cost as time.
- actual time format: startup time..total time, per loop.
  - Total node time approx = total time × loops.
  - Nested Loop inner node with many loops can be main cost even when one loop looks small.
- Rows Removed by Filter shows work wasted reading rows then throwing away.
  - Large removed count + Seq Scan usually means filter is selective but no useful index/access path, or planner expects many matches.
- Seq Scan is not always bad.
  - Good when returning large share of table, small table, or index would cause many random heap fetches.
  - My proof: 1997 orders 408/830 = 49%, Seq Scan remained cheapest.
  - My JSONB proof: order_notes 5 rows, 2 matched, Seq Scan despite GIN.
- Index Scan is not always good.
  - Many matches can mean many heap fetches. Bitmap Index Scan + Bitmap Heap Scan groups heap access.
  - Index Only Scan avoids heap when all needed columns in index and visibility map allows; Heap Fetches shows exceptions.
- Use EXPLAIN (ANALYZE, BUFFERS) for tuning.
  - shared hit = page found in PostgreSQL shared buffers/memory.
  - shared read = page read from OS/disk cache path.
  - High buffers means query touched many pages, even if time looks small on warm cache.
- Planning Time vs Execution Time:
  - Planning high: complex query, many partitions/joins, planner work.
  - Execution high: data access, joins, sort, aggregation, filter work.
- Warning: EXPLAIN ANALYZE executes statement.
  - For UPDATE/DELETE/INSERT test, wrap in BEGIN; EXPLAIN ANALYZE ...; ROLLBACK;
  - Still takes locks and does work until rollback.
- Tuning loop:
  1. Run EXPLAIN (ANALYZE, BUFFERS).
  2. Find highest actual time × loops.
  3. Check estimated vs actual rows there.
  4. Check Rows Removed by Filter and buffers.
  5. Change one thing: query form, index, statistics/ANALYZE, or data model.
  6. Run again and compare rows, buffers, time, plan shape.
- Interview line: EXPLAIN predicts, EXPLAIN ANALYZE proves; biggest clue is estimated rows versus actual rows at expensive node.

#### 2. Blocking vs Deadlocks — SQL Server
Video: https://www.youtube.com/embed/GBJXL0E2gFU?feature=oembed

- Blocking: one transaction holds lock, another waits for same resource.
  - Temporary. Ends when holder commits or rolls back.
  - Brief blocking is normal in busy OLTP.
  - Long blocking usually means long transaction, slow query holding locks, missing index causing many locks, or user/app leaving transaction open.
- Deadlock: cycle. A holds resource 1 and waits resource 2. B holds resource 2 and waits resource 1.
  - Neither can finish.
  - SQL Server detects cycle, chooses victim, rolls victim back, error 1205. Other transaction continues.
  - Application should retry deadlock victim transaction when safe/idempotent.
- Same row alone is blocking, not deadlock. Deadlock needs circular wait.
- User symptom difference:
  - Blocking: query hangs/waits.
  - Deadlock: one query errors and rolls back.
- Find blocking first:
  - Head blocker = session blocking others and not blocked itself.
  - Check blocking_session_id, wait_type, wait_time, open transaction, last query, application/host.
  - Do not kill first. Confirm owner, business impact, rollback time.
  - Killing blocker rolls back its transaction; rollback can take time and locks remain during rollback.
- Reduce blocking:
  - Keep transactions short. Do not wait for user input inside transaction.
  - Read/prepare data before BEGIN when possible.
  - Update rows in consistent order across code paths.
  - Add/tune indexes so update/delete seeks few rows instead of scanning and locking many rows/pages.
  - Avoid SELECT * and wide updates when only few columns needed.
  - Batch very large updates/deletes to reduce lock duration, while keeping correctness.
  - Consider READ COMMITTED SNAPSHOT / snapshot isolation for reader-writer blocking, after testing tempdb/version-store cost and update-conflict behavior.
- Reduce deadlocks:
  - Access tables/rows in same order everywhere.
  - Keep transaction short and lock late.
  - Covering/indexed access path reduces rows/pages locked and time holding locks.
  - Avoid scans inside update/delete when seek possible.
  - Retry error 1205 with small backoff, limited attempts.
  - Capture deadlock graph from system_health Extended Events; read victim, resources, lock modes, queries, indexes involved.
- Index connection:
  - Missing index can turn one-row update into scan, touching/locking many rows and increasing deadlock chance.
  - Good index narrows lock footprint and shortens transaction.
  - Extra indexes still cost writes; design for real query.
- PostgreSQL contrast:
  - Writer waits for writer on same row.
  - Plain reader reads old committed version under MVCC and does not wait.
  - SQL Server Read Committed reader can wait for writer unless snapshot-based isolation used.
- Interview line: blocking is queue, deadlock is cycle; fix blocking by shortening holder, fix deadlock by consistent order, smaller lock footprint, and retry.

#### 3. JSON / JSONB in PostgreSQL
Replacement video: https://www.youtube.com/watch?v=nxeUiRz4G-M
Original EDB link was unavailable when checked 2026-12-28.

- json stores exact input text: whitespace, key order, duplicate keys preserved. Queries reparse text.
- jsonb stores decomposed binary form: whitespace removed, key order not preserved, duplicate keys keep last value.
- Default choice: jsonb when querying/filtering/indexing.
- Use json only when exact original text/order/duplicate keys must be preserved, such as raw audit payload.
- Hybrid design is strongest:
  - Normal columns for stable, required, joined, filtered, sorted, constrained fields: id, status, customer_id, created_at, amount.
  - jsonb column for variable/sparse/changing attributes: channel details, optional coupon, device info, external payload extras.
  - Do not hide whole table inside jsonb. Reporting, constraints, joins, data quality become harder.
- Operators:
  - -> returns jsonb. Use to navigate nested object/array.
    - note->'address'->>'city'
  - ->> returns text. Use final compare/display.
    - note->>'channel' = 'web'
  - #> returns jsonb at path array.
    - note #> '{address,city}'
  - #>> returns text at path array.
    - note #>> '{address,city}'
  - @> containment: left document contains right document.
    - note @> '{"channel":"web"}'::jsonb
  - <@ contained by: reverse containment.
  - ? key exists.
    - note ? 'priority'
  - ?| any listed key exists.
    - note ?| array['coupon','priority']
  - ?& all listed keys exist.
    - note ?& array['channel','priority']
- ? , ?| , ?& check keys only, never values.
- Index choices:
  - GIN on whole jsonb supports @>, ?, ?|, ?& and jsonpath searches.
    - CREATE INDEX idx_order_notes_note_gin ON order_notes USING gin (note);
  - Expression B-tree for one repeated key/value filter.
    - CREATE INDEX idx_events_type ON events ((payload->>'type'));
    - Query must use same expression: payload->>'type' = 'refund'.
  - GIN is flexible for many keys, larger and costlier to maintain.
  - Expression index is smaller/faster for one known key, useless for other keys/expressions.
  - jsonb_path_ops GIN variant is smaller and faster for containment @>, but does not support key-existence ? operators.
- Planner still decides:
  - Small table or common value can Seq Scan even with GIN/expression index.
  - Check EXPLAIN (ANALYZE, BUFFERS), actual rows, rows removed, buffers.
- Type traps:
  - ->> returns text, so numeric compare needs cast: (payload->>'amount')::numeric > 100.
  - Missing key with ->> returns SQL NULL.
  - JSON null is value inside document; SQL NULL means no value. They are different.
  - jsonb duplicate keys: last value wins, earlier value lost.
- Building JSON from rows:
  - jsonb_build_object('channel','web','priority','high') builds object.
  - jsonb_agg(...) aggregates rows into JSON array.
  - to_jsonb(row) converts row/value to jsonb.
- Updating JSONB:
  - jsonb_set(note,'{priority}','"high"'::jsonb) returns new document; assign back with UPDATE.
  - note || '{"coupon":"SAVE10"}'::jsonb merges/overwrites top-level keys.
  - note - 'coupon' removes top-level key.
  - Frequent updates to many keys inside large document can rewrite whole value; normal columns may be better.
- Validation:
  - CHECK (jsonb_typeof(note)='object') ensures object, not array/scalar.
  - Extract important repeated keys into generated/stored columns or normal columns when reporting/constraint needs grow.
- My proofs:
  - order_notes channel web: ->> form and @> form both return 10249, 10250.
  - events type refund expression index matches payload->>'type' filter.
  - Bookings contact_data email key count 1,601,080 using ? operator.
- Interview line: jsonb for flexible attributes, normal columns for stable queried fields; GIN for containment/key existence, expression B-tree for one repeated key.
