# Session 16 — Memory Grants + Cardinality Estimation
Date: Thu 24 Dec 2026

## Idea
Cardinality estimation = optimizer guesses rows per operator before running.
Guess decides join type + memory grant for sort/hash.
Guess low: grant small, spill tempdb, Nested Loops wrong.
Guess high: memory wasted, other queries wait for grant.

## Practical 1 SQL Server (actual)
Sort: Estimated 21, Actual 21, Memory Grant 0.666667, Cost 14%.
Hash Match: Estimated 21, Actual 21, Memory Grant 0.33333, Cost 39%.
Exact estimate, small grant correct for 21 groups.

## Practical 2 PostgreSQL (actual)
Sort rows 21/21, quicksort 25kB, Buffers hit 29.
HashAggregate rows 21/21, Batches 1, Memory 32kB.
Hash Join rows 2155/2155. Seq Scans 2155 + 830 exact.
No spill. Execution 2.012 ms.

## Practical 3 Statistics refresh
UPDATE STATISTICS / ANALYZE, re-run: no change both engines.
Statistics already fresh, estimate already exact.
Refresh moves estimate only when data changed since last stats.

## Shutdown
Win: estimate vs actual read correctly both engines, spill signs known.
Gap: Q1 spill/join mechanism needed answer given.
Next: Session 17.
