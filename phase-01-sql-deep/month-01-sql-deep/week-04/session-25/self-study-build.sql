-- Q1 Question: Write incident first-hour list from blank.
-- Situation Black Friday 11am, orders timeout, CPU normal, disk busy,
-- three reports, deploy 10:30. Each item check, result meaning, next action.
-- Include NOT do line. Compare practical version, fix gaps, save both.

-- Q1 Answer:
-- 1 Scope/start time. 2 Active sessions/blocking. 3 Wait delta snapshots.
-- 4 Three reports reads/plan. 5 Deploy diff. 6 Orders actual plan.
-- 7 Data/selectivity change. 8 Index/statistics after evidence.
-- 9 Safe mitigation. 10 Communicate every 15 minutes.
-- NOT do restart, clear cache, blind index, blind statistics, blind kill.

-- Q2 Question: 4 lines database slow vs this query slow, why fix differs,
-- use CPU normal, disk busy, three reports, deploy 10:30.

-- Q2 Answer:
-- 1 Database slow: many queries/users/pages slow, shared resource/blocking.
-- 2 This query slow: one query/page/parameter slow, plan/read/estimate problem.
-- 3 Fix differs: shared resource fix vs query/index/statistics/parameter fix.
-- 4 Evidence points shared disk/report pressure first, deploy regression possible,
--   proof needed from sessions, wait delta, report reads, deploy diff, actual plan.
