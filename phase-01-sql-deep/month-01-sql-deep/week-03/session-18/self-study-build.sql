-- Session 18 self-study: questions with answers
-- Session date: Fri 25 Dec 2026. Started Sat 26 Dec 2026.

/* ============================================================
   Q1 QUESTION
   Write names of all five anti-patterns.
   Choose two, write bad/fixed queries in one engine,
   run both, confirm result and plan difference.
   ============================================================ */

/* Q1 ANSWER

Five anti-patterns:
1. Function on indexed column.
2. SELECT * causing extra columns/lookup.
3. NOT IN with NULL.
4. Implicit conversion from type mismatch.
5. Leading-wildcard LIKE '%text%'.

Chosen examples: SQL Server Northwind.
*/

-- Chosen example 1: function on column, bad form.
SELECT OrderID, OrderDate
FROM dbo.Orders
WHERE YEAR(OrderDate) = 1997;

-- Chosen example 1: fixed date-range form.
SELECT OrderID, OrderDate
FROM dbo.Orders
WHERE OrderDate >= '1997-01-01'
  AND OrderDate < '1998-01-01';

-- Result: both 408 rows, both scan here because 408/830 = 49%.
-- Range form can seek when the date range is selective.

-- Chosen example 2: NOT IN with NULL, bad form.
SELECT OrderID, ShipRegion
FROM dbo.Orders
WHERE ShipRegion NOT IN (SELECT Region FROM dbo.Employees);

-- Chosen example 2: fixed NOT EXISTS form.
SELECT o.OrderID, o.ShipRegion
FROM dbo.Orders o
WHERE o.ShipRegion IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM dbo.Employees e
      WHERE e.Region = o.ShipRegion
  );

-- Result: bad form 0 rows because Employees.Region contains NULL;
-- fixed form 304 rows.

/* ============================================================
   Q2 QUESTION
   SQL Server fragmentation report shows one index with
   avg_fragmentation_in_percent = 85.

   Write:
   1. What you do.
   2. What you check before doing it, 2 lines.
   3. Why not rebuild every index nightly "just in case"?
   ============================================================ */

/* Q2 ANSWER

1. Do not rebuild from 85% alone. First check page_count, index size,
   and whether queries using it are actually slow. If the index is
   large enough and fragmentation is hurting scans, rebuild that one
   index in a maintenance window, online if edition/workload allows.
   If small, leave it.

2. Check page_count/size first: 85% on 4 pages is nothing; 85% on
   100,000 pages may matter. Also check usage/workload, maintenance
   window, disk/log space, and blocking/locking impact.

3. Nightly rebuild-all wastes CPU, I/O, transaction log, and the
   maintenance window; can block work, evict useful cache, and rebuild
   indexes that were already fine. Maintenance should be selective,
   based on size, fragmentation, and real query pain.
*/
