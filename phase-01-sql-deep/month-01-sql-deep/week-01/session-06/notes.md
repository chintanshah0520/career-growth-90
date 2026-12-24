# Session 6 — Project 1 starts: make Northwind slow, then start fixing it
Date worked: Fri 18 Dec 2026 (evening)

## What I built
- Report query joining Orders, Customers, [Order Details], filter RequiredDate, sort OrderDate.
- Before: 2,155 rows; logical reads Customers 5, Orders 22, Order Details 11; clustered scans x3, Hash Match joins x2, Sort; highest cost Hash Match with Order Details. Saved in project-1-slow-query/before.md.
- Fix 1 prediction: index on RequiredDate INCLUDE (OrderDate, Freight, ShipName) would seek and remove Sort. Result: no change.
- Fix 2: index (OrderDate, RequiredDate) INCLUDE (Freight, ShipName). Result: still no change.
- Narrowed filter RequiredDate > '1998-04-01': 389 rows, Sort stayed, reads same.
- Improvement: one-month from-to range + covering index ix_orders_required_cover (RequiredDate) INCLUDE (OrderDate, Freight, ShipName, CustomerID): all seeks, 178 rows, reads Orders 1 / Customers 144 / Order Details 145 (Orders 22 -> 1; other two are one seek per row). Sort location changed with plan shape.
- Saved in project-1-slow-query/fix-1.md and README.md (4 parts).

## Lessons
- INCLUDE columns are not ordered; only key columns give sort order.
- Hash Match joins destroy input order, so ORDER BY still needs a Sort after the join.
- Index helps only when the query needs few rows: selectivity first, covering index second.
- Sort location moves with estimated rows and join type: sort early on small input, sort late after hash join.
- On 830 rows the scan is already cheap; plan-shape change is the proof that matters at scale.

## Shutdown note
- Done: Project 1 before plan saved, two index fixes tried honestly, improvement proven with selective range + covering index, README 4 parts written.
- Next: Session 7 weekly brush-up 1.
- Blocker: none.
