-- Session 1B self-study (annotation — queries given, task is explaining the numbers)
-- Q1 and Q2 were covered during the practical; annotations written from that work.

-- ============================================================
-- Q1 (SQL Server): Germany query, STATISTICS IO/TIME + Ctrl+M
-- ============================================================
SET STATISTICS IO ON; SET STATISTICS TIME ON;
SELECT OrderID, OrderDate, ShipCountry
FROM Orders
WHERE ShipCountry = 'Germany'
ORDER BY OrderDate DESC;
SET STATISTICS IO OFF; SET STATISTICS TIME OFF;

-- Sort Estimated I/O Cost = 0.0112613
--   Counts: the estimated cost of the disk/page reading work for the sort.
-- Sort Estimated CPU Cost = 0.0014191
--   Counts: the estimated cost of the processor work for the sort.
-- Sort Cost % = 42%
--   Counts: the sort's share of the whole query's estimated cost.
--   (Scan was 58%, sort 42% — together 100%.)
-- Scan logical reads = 22
--   Counts: pages read from memory to scan Orders (all 830 orders = 22 pages).
--   The number to compare before/after an index change.
-- CPU time = 0 ms
--   Counts: milliseconds of actual processor work (under 1 ms here).
-- Elapsed time = 178 ms
--   Counts: wall-clock milliseconds from start to finish, including waiting
--   and returning rows to SSMS. Elapsed >> CPU = waiting, not computing.
-- Scan Estimated Number of Rows = 122, Actual Number of Rows = 122
--   Counts: rows the engine predicted vs rows that really came out.
--   Equal here = the statistics were accurate.

-- ============================================================
-- Q2 (PostgreSQL): London query, EXPLAIN (ANALYZE, BUFFERS)
-- ============================================================
EXPLAIN (ANALYZE, BUFFERS)
SELECT c.company_name, COUNT(*) AS order_count
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
WHERE c.city = 'London'
GROUP BY c.company_name;

-- Orders scan total cost = 22.30 (cost=0.00..22.30)
--   Counts: the planner's estimated total work for reading all 830 orders,
--   in its own comparison units.
-- Orders scan actual total time = 1.970 ms (actual time=1.616..1.970), loops=1
--   Counts: real measured milliseconds until the last row came out.
--   loops=1, so no multiplication: true total = 1.970 ms.
-- Orders scan Buffers: shared read=14, shared hit = 0 on this node
--   read counts pages that had to come from disk;
--   hit counts pages already found in memory.
--   (Whole query: shared read=16 — cold cache this run.)
-- Hash Join estimated rows = 55, actual rows = 46
--   Counts: joined rows the planner predicted vs rows that really matched.
-- Why the top cost number (28.13) is not a time:
--   Cost is an arbitrary unit the planner uses to compare plans against each
--   other; it is not measured in milliseconds. The real time is in
--   actual time / Execution Time (4.996 ms here).

-- ============================================================
-- Q3 (SQL Server): Germany query logical steps + alias line
-- ============================================================
SELECT OrderID, OrderDate, ShipCountry
FROM Orders
WHERE ShipCountry = 'Germany'
ORDER BY OrderDate DESC;

-- Logical steps in engine order, rows left after each step:
--   FROM     -> 830 rows (all orders)
--   WHERE    -> 122 rows (only ShipCountry = 'Germany')
--   SELECT   -> 122 rows (3 columns picked, row count unchanged)
--   ORDER BY -> 122 rows (sorted by OrderDate DESC, newest first)
-- Alias line: a name created with AS in SELECT cannot be used in WHERE
-- because WHERE comes before SELECT, but ORDER BY comes after SELECT,
-- so the alias can be used there.
