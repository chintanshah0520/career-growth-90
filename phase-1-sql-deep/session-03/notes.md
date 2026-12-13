# Session 3 — Clustered vs non-clustered + Query Store
Date: Sun 13 Dec 2026 (session scheduled Thu 10 Dec 2026)

## Reading
1. Microsoft Learn — Optimize with Indexes ("Use rowstore indexes" part:
   when a clustered index fits, when a nonclustered index fits, write cost):
   https://learn.microsoft.com/en-us/training/modules/design-implement-database-objects/4-design-implement-indexes
2. Explore Query Store:
   https://learn.microsoft.com/en-us/training/modules/explore-query-performance-optimization/5-explore-query-store/?ns-enrollment-type=learningpath&ns-enrollment-id=learn.wwl.optimize-query-performance-sql-server

## Practical — practice table (clustered vs nonclustered)
Built dbo.OrdersIndexPractice as a copy of Orders, with a clustered index
on OrderID and a nonclustered index on ShipCountry.
- WHERE OrderID = 10248 -> Clustered Index SEEK. The clustered index is the
  table itself, sorted by OrderID, so the engine walks the B-tree straight
  to that one row. All columns are right there — no lookup needed.
- WHERE ShipCountry = 'Germany' -> SCAN. The nonclustered index holds only
  ShipCountry + OrderID; the query also needs OrderDate, so using it means
  a Key Lookup for each of the 122 Germany rows. Scanning the clustered
  index once is cheaper, so the optimizer scanned — no lookup operator
  appeared in either plan.
- Pattern across sessions: few rows matching (ALFKI, 6) -> seek + lookup
  wins; many rows matching (Germany 122, 1997 orders 408) -> scan wins.
  The optimizer always compares "seek + lookups" vs "read it all once";
  selectivity decides.

## Practical — Query Store
Enabled: ALTER DATABASE Northwind SET QUERY_STORE = ON (OPERATION_MODE = READ_WRITE);
Germany query (SELECT OrderID, OrderDate, ShipCountry FROM dbo.Orders
WHERE ShipCountry = 'Germany' ORDER BY OrderDate DESC):
- Executions count = 14, Average Duration = 2.07 ms
  (found in Object Explorer -> Northwind -> Query Store ->
  Top Resource Consuming Queries).
- Query Store remembers every run of a query, not just the last one.
  Executions x average duration is the number that matters for
  "which queries cost us the most this week?"

## Practical — break it: duplicate indexes
Created two identical nonclustered indexes on Orders(ShipCountry).
- Result: NEITHER duplicate was used — the plan used the clustered index
  (scan), for the same cost reason as above (122 rows + lookups > one scan).
- The two duplicates are identical, so neither copy is better than the other.
- Lesson: a duplicate index gives no read benefit — the plan ignores it —
  but every INSERT and UPDATE still pays to maintain it.
  Pure write cost, zero gain. (Session 2 Q2, seen live.)
- Cleaned up: dropped both duplicates and the practice table.

## PostgreSQL equivalent
PostgreSQL indexes are the nonclustered kind (table is a heap, every index
points to rows). idx_orders_ship_country_practice on orders(ship_country),
EXPLAIN ANALYZE on the Germany query, then dropped the index.

## Self-study Q1 — clustered key for Order_Details
Table: Order_Details(OrderID FK to Orders, ProductID FK to Products,
UnitPrice, Quantity, Discount). One order has many lines; one product is
on many orders.
- (a) Clustered key: OrderID + ProductID together — the pair is unique
  (one product appears once per order), and the clustered key is the
  table's physical order, so all lines of one order sit together on the
  same pages.
- (b) For "all order lines for ProductID 31": nonclustered index on
  ProductID INCLUDE (UnitPrice, Quantity, Discount) — covering index.
  OrderID does not need to be in INCLUDE: every nonclustered index already
  carries the clustered key (OrderID, ProductID) in its leaf pages.
- (c) ProductID alone cannot be the clustered key: it repeats across many
  orders, so it cannot identify a line by itself; and a table has only ONE
  clustered index — one physical order — already used for
  OrderID + ProductID. Sorting by ProductID instead would scatter each
  order's lines all over the table.

## Self-study Q2 — LastName index and the lookup
Table: Employees(EmployeeID PK, LastName, FirstName, Title, City, Country).
- (a) CREATE NONCLUSTERED INDEX IX_Employees_LastName ON Employees(LastName);
- (b) If FirstName and City are not in the index, the engine must do a
  Key Lookup for each matching row: take the EmployeeID from the index and
  go back to the clustered index to fetch FirstName and City — one extra
  trip per row. Fix: INCLUDE (FirstName, City) makes it covering.
- (c) PostgreSQL: CREATE INDEX idx_employees_last_name ON employees(last_name);

## Shutdown note
- Finished: Session 3 practical (seek vs scan on practice table, Query
  Store 14 executions / 2.07 ms, duplicate indexes ignored by the plan),
  self-study Q1 + Q2.
- Pending: save these 3 files to GitHub (phase-1-sql-deep/session-03/)
  and reply Done. Session 4 is next.
- Decision: clustered key = the table's one physical order; choose it for
  the access pattern that must read rows together, cover the rest with
  nonclustered indexes.
