# Session 2 — Spot the full scan + what a B-tree index does
Date: Fri 11 Dec 2026 (session scheduled Wed 9 Dec 2026)

## PostgreSQL practical — before/after index on order_date
Query: orders in 1997 (order_date >= '1997-01-01' AND order_date < '1998-01-01').
- BEFORE (no index on order_date): Seq Scan on orders,
  cost 0.00..26.45, rows est 409 / actual 408, Rows Removed by Filter 422,
  Buffers shared hit=14, Execution Time 0.268 ms.
- Created: CREATE INDEX idx_orders_order_date ON orders (order_date);
- AFTER: Seq Scan on orders again — same plan, same cost, Buffers hit=14,
  Execution Time 0.189 ms (noise, plan identical).
- Why: 408 of 830 rows match 1997 = 49% of the table. Jumping through an
  index for half the table is more work than reading the table once,
  so the planner kept the Seq Scan. The index exists; using it was not cheaper.
- Lesson: an index existing does not mean the engine will use it.
  The planner compares costs and picks the smaller one.
- To SEE the index used: narrow the range to one month
  (order_date >= '1997-06-01' AND order_date < '1997-07-01', ~30-40 rows),
  or force it once for learning with SET enable_seqscan = off
  (learning tool only, never a real setting; the forced plan costs MORE,
  which proves the planner was right).

## SQL Server practical — before/after index on OrderDate
- The Northwind install script already created an index named OrderDate on
  Orders, so check first (sys.indexes), drop it for the experiment,
  run the 1997 query (scan), CREATE INDEX OrderDate ON Orders(OrderDate)
  puts it back, run again and compare plans.

## B-tree drawing (root -> intermediate -> leaf)
The index is a sorted tree of pages. To find a value, start at the top page,
follow the right pointer down, land on the exact leaf page — a few page reads
instead of reading the whole table.

                [ ROOT page ]
              1996-08 | 1997-05
              /        |        \
   [INTERMEDIATE] [INTERMEDIATE] [INTERMEDIATE]
     1996-09        1997-06        1997-11
      /   \          /    \          /    \
  [LEAF] [LEAF]   [LEAF] [LEAF]   [LEAF] [LEAF]
  dates  dates    dates  dates    dates  dates
  + row  + row    + row  + row    + row  + row
  pointer         pointer         pointer

- Root page: a few separator values splitting the whole range into sections.
- Intermediate pages: same idea one level down, narrower ranges.
- Leaf pages: the actual indexed values in sorted order, each with a pointer
  to its row. Leaves are linked left-to-right, so a range (all of June 1997)
  is fast: seek to the first value, then walk sideways.
- Example seek for 1997-06-15: root says go right -> intermediate narrows to
  the June section -> leaf holds the June dates. ~3 page reads vs 14 for a scan.

## Self-study Q1 — designing one index for a report
Report: ProductName and UnitPrice for Category 1, sorted by UnitPrice DESC.
- (a) First attempt missed the ORDER BY. With it added, the plan was a
  Clustered Index Scan — expected a nonclustered index, but the existing
  CategoryID index holds only CategoryID + ProductID. The report also needs
  ProductName and UnitPrice, so using that index means a Key Lookup per row.
  Products has 77 rows; scanning the whole clustered index is cheaper.
- (b) Designs tried, in order:
  1. Index on UnitPrice only — does not serve the CategoryID filter;
     CategoryID/ProductName missing means lookups.
  2. (UnitPrice, CategoryID) INCLUDE (ProductName) — prediction: Sort gone,
     Index Seek. Actual: Index SCAN, no Sort, logical reads 2.
     Sort gone because the index is in price order; but Category 1 rows are
     scattered through it (UnitPrice is first), so no seek — the whole index
     is walked and filtered. No Key Lookups (ProductName in INCLUDE).
  3. (CategoryID, UnitPrice) INCLUDE (ProductName) — Index SEEK, no Sort.
     The index is sorted by CategoryID first and by UnitPrice within each
     category, so the engine seeks to the Category 1 section and reads it
     in order (backwards for DESC). Rows come out already sorted.
- (d) The sort disappeared because the index delivers rows in the order the
  report asks for. Same columns, different order, different plan:
  column order is the design.
- Seek vs scan: seek reads only the matching section; scan reads the whole
  index. Seek wins when the filter is selective. When most rows match
  (1997 = 49% of orders), a scan can genuinely be cheaper and the planner
  chooses it even when a seek is possible.

## Self-study Q1 in PostgreSQL — same design, different names
- Same report and same index design; names are lowercase underscore
  (products, category_id, unit_price, product_name).
- PostgreSQL has no clustered index: the table is a heap, every index
  points to rows. Plan words: Seq Scan / Index Scan.
- CREATE INDEX idx_products_category_price
    ON products (category_id, unit_price) INCLUDE (product_name);
  INCLUDE works the same: display column rides in the leaf pages.

## Self-study Q2 — why not index every column
- Not every column is filtered or sorted on its own; indexes should match
  the column combinations applications actually use (filter + sort + display).
- Each extra index adds write cost: every INSERT/UPDATE/DELETE must maintain
  it, plus the storage it takes. Index everything and one row insert becomes
  writing the row plus updating every index.
- Duplicate or overlapping indexes pay that maintenance cost twice for the
  same benefit.

## Shutdown note
- Finished: Session 2 practical (PostgreSQL before/after + B-tree drawing),
  self-study Q1 (three index designs tested, seek vs scan understood),
  Q2 (write cost + duplicate), PostgreSQL form of Q1.
- Pending: save these 3 files to GitHub (phase-1-sql-deep/session-02/)
  and reply Done. Session 3 is next.
- Decision: index design rule learned — filter column first, sort column
  second, display columns in INCLUDE.
