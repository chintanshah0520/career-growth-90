# Session 4 — pg_stat_statements + covering indexes
Date: Wed 16 Dec 2026 (session scheduled Fri 11 Dec 2026)

## Reading
1. pg_stat_statements: https://www.postgresql.org/docs/current/pgstatstatements.html
2. Microsoft Learn — CREATE INDEX, "Included columns in indexes" part:
   https://learn.microsoft.com/en-us/sql/t-sql/statements/create-index-transact-sql?view=sql-server-ver15

## Practical — pg_stat_statements (PostgreSQL)
- Local PostgreSQL: CREATE EXTENSION failed —
  ERROR: pg_stat_statements must be loaded via "shared_preload_libraries"
  (SQL state 55000). SHOW shared_preload_libraries returned empty.
  The extension must be loaded at server startup via postgresql.conf
  (shared_preload_libraries = 'pg_stat_statements') + service restart;
  changing that on the shared laptop needs the owner's permission.
- On Neon the extension already exists ("already exists, skipping"),
  so this part ran on Neon.
- Northwind workload (3 queries), then the view sorted by total time:
  top row was CREATE EXTENSION itself (1 call, 161.7 ms); next rows were
  the tool's own catalog queries (pg_catalog.pg_attribute,
  pg_show_all_settings, pg_roles). Workload queries: customer order count
  1 call, mean 1.88 ms, 89 rows; company join 1 call, mean 1.67 ms, 89 rows.
  Nothing is a problem query on an 830-row table.
- The view normalizes queries: literal values become $1, $2 placeholders,
  so the same query shape groups into one row with calls counted.
  It also records the tool's catalog/dashboard queries — ignore that noise.
  It only counts queries run since the extension was created / server start.
- Pagila (already loaded locally, database Pagila, film = 1,000; queries run
  where pg_stat_statements works): 5 varied queries (join, group-by,
  date filter, subquery, filter+sort), then the view again:
  - Top workload query: payment SUM(amount) by customer_id —
    3 calls, total 656.9 ms, mean 219 ms. Payment is Pagila's big table
    and the first run was cold (pages read from disk, not memory);
    mean mixes the slow first run with warm runs.
  - Rental join (rental -> inventory -> film): 3 calls, mean 24.7 ms.
  - Film subquery mean 1.29 ms; film filter+sort mean 1.14 ms.
  - Lesson: calls + total + mean together tell the story; table size and
    cache state dominate. This view is PostgreSQL's Query Store idea:
    "which queries cost the most?"

## Practical — covering-index drill (both engines)
1997 orders query: SELECT OrderDate, CustomerID, Freight ... WHERE
OrderDate in 1997 (PostgreSQL: order_date, customer_id, freight).
- SQL Server: BEFORE Index Scan -> created
  IX_Orders_OrderDate_CoverPractice ON Orders(OrderDate)
  INCLUDE (CustomerID, Freight) -> AFTER Index Seek.
  Before, the existing OrderDate index lacked CustomerID/Freight, so the
  optimizer scanned rather than seek + 408 lookups. After, everything the
  query needs is in the index leaf pages: seek to the 1997 section, read
  in order, no lookups.
- PostgreSQL: BEFORE Seq Scan -> created
  idx_orders_order_date_cover_practice ON orders(order_date)
  INCLUDE (customer_id, freight) -> AFTER Index Scan.
- Lesson: a covering index turns seek + lookup-per-row into one seek that
  reads only the index — INCLUDE carries the display columns so the table
  is never visited. Practice indexes dropped after the drill.

## Self-study Q1 — SQL Server covering index for VINET
Orders(OrderID PK, CustomerID FK, EmployeeID, OrderDate, Freight,
ShipCountry); clustered PK_Orders; nonclustered on CustomerID (holds
CustomerID + OrderID), EmployeeID, OrderDate, ShippedDate, ShipPostalCode.
- (a) SELECT CustomerID, OrderDate, Freight FROM Orders
  WHERE CustomerID = 'VINET'; -> Index Seek + Key Lookup per row
  (existing CustomerID index lacks OrderDate/Freight).
- (b) CREATE NONCLUSTERED INDEX IX_Orders_CustomerID
  ON dbo.Orders(CustomerID) INCLUDE (OrderDate, Freight);
- (c) After: Index Seek, no lookup.
- (d) CustomerID is the key because the WHERE clause filters on it — the
  engine seeks by it. OrderDate and Freight are display-only, so they
  ride in INCLUDE. Filter column = key, display columns = INCLUDE.

## Self-study Q2 — PostgreSQL version
orders(order_id PK, customer_id FK, order_date, freight); orders_pkey.
- (a) EXPLAIN ANALYZE SELECT customer_id, order_date, freight FROM orders
  WHERE customer_id = 'VINET'; then
  CREATE INDEX idx_orders_customer_id
  ON orders(customer_id) INCLUDE (order_date, freight);
- (b) Before Seq Scan -> After Index Scan.
- (c) Syntax difference: lowercase underscore names; PostgreSQL writes
  CREATE INDEX (no NONCLUSTERED keyword — every PostgreSQL index is the
  nonclustered kind). INCLUDE (...) is identical in both engines.

## Self-study Q3 — does the Q1 index help SELECT * WHERE Freight > 100?
No. Freight is not the key column (only INCLUDE), so there is no Freight
order to seek in — the engine would scan the whole index checking every
value. And SELECT * needs every column, which the index does not hold, so
matching rows would still need Key Lookups. Scan + lookups loses; the
engine uses the clustered index (scan of the table itself) instead.

## Shutdown note
- Finished: Session 4 practical (pg_stat_statements on Neon after the local
  shared_preload_libraries error; Northwind + Pagila workload numbers;
  covering-index drill Scan->Seek in SQL Server, Seq Scan->Index Scan in
  PostgreSQL), self-study Q1/Q2/Q3.
- Pending: save these 3 files to GitHub (phase-1-sql-deep/session-04/)
  and reply Done. Session 5 is next. Optional later: with the laptop
  owner's permission, set shared_preload_libraries = 'pg_stat_statements'
  locally + restart postgresql-x64-19.
- Decision: filter column = index key, display columns = INCLUDE;
  an index only helps queries whose filter matches its key and whose
  select list it covers.
