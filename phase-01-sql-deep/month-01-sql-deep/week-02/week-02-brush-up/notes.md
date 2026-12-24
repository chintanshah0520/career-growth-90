# Week 2 Brush-up (Session 14)
Date: Wed 23 Dec 2026

## Redo
- R1: first DESC newest-first, corrected ASC oldest-first + ROWS frame + OrderID tie-breaker.
- R2: correct first try, CTE total then AVG(total) subquery.
- R3 SQL Server: B waits; C also waits Read Committed (X blocks S). PG C would see old committed, MVCC.

## Timed mix
- P1 rank correct.
- P2 Germany scan+sort: no ShipCountry index; 122/830 low selectivity, lookups costly, no index gives Germany in OrderDate order.
- P3 INCLUDE OrderDate not ordered, Sort stays; key (CustomerID, OrderDate) fixes.
- P4 PG: Tab2 waits, Tab3 old committed value, MVCC.
- P5 HAVING correct, ORDER BY DESC fix; Seq Scan+HashAggregate right for all rows.

## Rule added
Brush-up/project questions show table definitions, PK/FK, whole index definitions. Plan updated all 44 sessions.

## Stuck list / warm-ups
- INCLUDE vs key order. ASC/DESC running total. Reader blocking SQL vs PG.

## Shutdown
Win: R2+P1+P4 correct, P3 mechanism understood.
Gap: order direction + INCLUDE ordering first try.
Next: Session 15.
