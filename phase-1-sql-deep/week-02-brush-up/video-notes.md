# Week 2 Video Notes

## Video 1: Window Functions & Analytical SQL
https://www.youtube.com/watch?v=oMu6RKLq2s0
Main contents:
- Window = calculation over related rows without collapsing rows, unlike GROUP BY.
- Three parts: PARTITION BY group, ORDER BY sequence inside group, frame = rows visible to current row.
- Families: ranking ROW_NUMBER/RANK/DENSE_RANK; offset LAG/LEAD/FIRST_VALUE/LAST_VALUE; aggregate SUM/AVG/COUNT OVER.
- Frame units: ROWS physical rows; RANGE value distance, peers (equal ORDER BY) included together; GROUPS peer groups.
- Default trap: ORDER BY in OVER, no frame = RANGE UNBOUNDED PRECEDING TO CURRENT ROW. Same-date orders share one running total step.
- No ORDER BY in OVER = whole partition frame, total repeated every row.
- Moving window: ROWS BETWEEN 6 PRECEDING AND CURRENT ROW = 7-row average; RANGE interval = last N days, different when days missing.
- LAST_VALUE default frame ends at current row, returns current value, classic bug; needs UNBOUNDED FOLLOWING frame.
- Sort cost: window needs partition/order sort; index matching PARTITION+ORDER can avoid sort; large sort can spill to disk/tempdb.
- Interview line: ROWS counts rows, RANGE compares values; explicit ROWS + unique tie-breaker for running balance.
New point: default RANGE peer behaviour.

## Video 2: How Databases Lock Your Data (ACID)
https://www.youtube.com/watch?v=wIa-zbRqqIg
Main contents:
- Problem: two transactions read balance 1000, both write, lost update. Concurrency without rules corrupts data.
- ACID: Atomicity all/none; Consistency rules hold; Isolation no interference beyond level; Durability committed survives crash via log.
- Locks simple fix: padlock row, others wait. Shared read vs Exclusive write.
- Deadlock: A locks row1 needs row2, B locks row2 needs row1, cycle forever. Wait-for graph detection, victim rollback, retry.
- MVCC real solution: multiple row versions, snapshot per transaction, update creates version not overwrite. Readers never block writers, writers never block readers; writer-writer same row still waits.
- Isolation slider: Read Uncommitted dirty; Read Committed committed only, can change between reads; Repeatable Read same row stable, phantoms possible (engine dependent); Serializable as-if-alone, safest slowest.
- Tradeoff: higher isolation = correctness up, concurrency/throughput down, aborts/retries up. Default Read Committed most systems; choose per operation, not globally.
- Interview line: locks protect writes; MVCC protects reads from waiting; isolation level chooses which anomalies you accept.
New point: wait-for graph + MVCC version timeline.
