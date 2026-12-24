# Week 1 brush-up — video notes

## Video 1: SQL Server Query Performance Tuning (plans, indexes, statistics)
https://www.youtube-nocookie.com/embed/CuyjVllX-_0?rel=0
- New point: measure before fixing — actual plan + logical reads first, change one thing, measure again. Same method as Project 1 before/fix files.
- Estimated vs actual rows mismatch is the fastest clue that statistics or the estimate are wrong.
- An index is a trade: faster reads, slower writes. Duplicate/unused indexes only charge write cost.

## Video 2: SQLServerFast Execution Plan Training, Block 1 (chapters 1-3)
http://sqlserverfast.com/the-sqlserverfast-execution-plan-video-training/the-sqlserverfast-execution-plan-video-training-block-1-basic-level/
- New point: T-SQL is declarative — you say WHAT you want, the optimizer decides HOW. The execution plan is that HOW, which is why the same query can get different plans.
- Three ways to request a plan: estimated (Ctrl+L, compiles, runs nothing), actual (Ctrl+M, runs and measures), and SET statements / plan cache / Query Store for plans already used.
- Reading a plan: data flows right-to-left (leaf operators produce rows, root consumes), even though we read the diagram left-to-right. Arrow thickness = row count.
- There are no bad operators — a scan or hash join is only bad when a cheaper shape exists for that data size and selectivity.

## Video 3: Query Store — find slow queries, compare plans, force a plan
https://biglandnetwork.com/sql-server-query-store-find-slow-queries-force-plan-beginners/
- New point: Query Store is the black box recorder inside the database — query text, every plan, and runtime stats survive restarts. Plan cache forgets; Query Store remembers (30 days by default).
- Sort by TOTAL work (executions x reads/duration), not by single-run duration or execution count. A query running 20x at 991 reads beats 50x at 3 reads.
- Durations in Query Store views are microseconds — divide by 1000 for ms.
- Plan regression: fast Monday with plan A, slow Tuesday with plan B after statistics update/restart. Force the good plan: EXEC sp_query_store_force_plan @query_id = ..., @plan_id = ...; unforce with sp_query_store_unforce_plan. Forcing survives restarts; if its index is dropped, forcing fails and a new plan compiles.
- SSMS reports: Top Resource Consuming Queries (start here), Regressed Queries, Queries With High Variation (often parameter sniffing), Queries With Forced Plans.
- Capture mode AUTO for production (skips tiny rare queries), ALL only for demos. Store full (1000 MB default) switches to READ_ONLY and stops recording.
