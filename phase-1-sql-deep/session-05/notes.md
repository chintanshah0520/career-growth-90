# Session 5 — When NOT to index + statistics and stale plans
Date worked: Wed 16 Dec 2026 (evening)

## Duplicate indexes — SQL Server (Northwind, SSMS)
- Created IX_Orders_OrderDate_PracticeA on (OrderDate) and IX_Orders_OrderDate_PracticeB on (OrderDate, CustomerID).
- 1997 query plan used PracticeB. Index A was never chosen — B's first key is OrderDate, so B covers everything A can do.
- Write cost, first try: UPDATE Freight on 678 rows, logical reads 20 with indexes and 20 without. Freight is not in either index, so the indexes were not maintained. STATISTICS IO counts reads; index maintenance is writes.
- Write cost, corrected: UPDATE OrderDate (inside both indexes) on 678 rows — more than 5,000 logical reads with both indexes, only 20 without. Each updated row is found, deleted and re-inserted in index A, then again in index B.
- Rule: every INSERT and DELETE maintains every index. An UPDATE maintains only indexes containing the changed column. An unused duplicate index charges write cost forever and pays back nothing — drop it.
- Decision: keep B (OrderDate, CustomerID), drop A (OrderDate).

## Duplicate indexes — PostgreSQL (Northwind)
- Created idx_orders_order_date_practice_a on (order_date) and idx_orders_order_date_practice_b on (order_date, customer_id), then dropped both from the real table.
- Write cost on a copy, updating indexed order_date on 678 rows:
  - With both indexes: Buffers shared hit=4753, dirtied=26, actual time 16.279 ms.
  - Without indexes: Buffers shared hit=2038, dirtied=12, actual time 11.967 ms.
- More than double the buffer touches with the two indexes. Same lesson as SQL Server.
- Estimated rows on the fresh copies were 277 and 85 vs actual 678 — new copies have rough/no statistics. That leads into the statistics part.

## Statistics — PostgreSQL
Germany query on orders_stats_practice, estimated vs actual rows:
1. Before bulk update: estimated 1, actual 122. Fresh copy, no statistics yet — planner guessed.
2. After UPDATE France -> Germany (77 rows): estimated 130, actual 199. Estimate stale/partial.
3. After ANALYZE: estimated 199, actual 199. Exact.
- Stale statistics = wrong estimates = wrong plan choices. ANALYZE fixes it.

## Statistics — SQL Server
Germany query on OrdersStatsPractice, estimated vs actual rows:
- Bulk update France -> Germany moved 77 rows (same as PostgreSQL).
- After update, before refresh: estimated 122, actual 199 — statistics still described the old data.
- After UPDATE STATISTICS + OPTION (RECOMPILE): estimated 199, actual 199 — exact.
- Plan cache can hide refreshed statistics: re-running the identical query may reuse the old compiled plan with the old estimate. OPTION (RECOMPILE) forces a new plan so the new estimate shows.
- Auto-update statistics threshold is roughly 500 row modifications for a small table; 77 rows did not trigger it, so the manual UPDATE STATISTICS was the step that mattered.
- Final check on real Orders: 1997 query estimated 408 = actual 408, estimate already correct; UPDATE STATISTICS dbo.Orders had nothing to fix there. 830 is the whole table row count the scan reads.

## Checklist
Built "When a fast query suddenly goes slow" (5 steps) as its own file: slow-query-checklist.md. Corrected after self-study Q2 (second commit).

## Shutdown note
- Done: duplicate-index write cost measured both engines; statistics stale/refresh proven both engines; checklist built; self-study Q1/Q2 answered.
- Next: Session 6.
- Blocker: none.
