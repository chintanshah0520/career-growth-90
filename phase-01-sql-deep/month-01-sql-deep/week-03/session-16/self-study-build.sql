-- ============================================================
-- Session 16 Self-Study: Questions with Answers
-- ============================================================

-- Q1: Estimated 10 rows, Actual 10,000 join rows.
--     Spill? Wrong join type? Both? First check?
-- A1: Spill yes, grant sized 10, hash/sort spills tempdb.
--     Wrong join yes, Nested Loops chosen, 10,000 lookups;
--     Hash/Merge better. Both together, plan built on false estimate.
--     First check statistics freshness, estimate vs actual;
--     then skew, parameter, join condition.

-- Q2: Why sort spills when memory grant too small?
-- A2: Grant reserved from estimated rows/width before execution.
--     Actual rows do not fit, chunks written tempdb, merge from disk.
