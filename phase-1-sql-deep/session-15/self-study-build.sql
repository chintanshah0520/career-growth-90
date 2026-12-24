-- Q1: Top wait LCK_M_X, what / first check / blocker action?
-- A1: Sessions waiting exclusive lock held by open transaction.
--     Check sys.dm_exec_requests blocking_session_id (or sp_who2 BlkBy).
--     Contact owner, confirm commit/rollback; KILL last, rollback cost.

-- Q2: Why restart bad fix?
-- A2: Clears cumulative counters, evidence destroyed, root cause unknown,
--     waits return. Downtime, rollback/recovery, cold cache, necessary
--     processes stopped, bad for data/application.
