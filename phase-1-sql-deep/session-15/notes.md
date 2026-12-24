# Session 15 — Wait Stats + DMVs Intro
Date: Thu 24 Dec 2026

## Idea
Slow = waiting. Wait type says for what: disk PAGEIOLATCH, lock LCK_M_X/U,
CPU SOS_SCHEDULER_YIELD, parallelism CXPACKET, log WRITELOG,
client ASYNC_NETWORK_IO. Counters cumulative since start/last clear:
compare change over interval, filter idle/background waits.

## Practical 1 SQL Server top waits (actual)
SOS_WORK_DISPATCHER 43,074,648 tasks, 21,602,261,754 ms — background idle, ignore.
PWAIT_EXTENSIBILITY_CLEANUP_TASK 455,743,799 ms — background, ignore.
PVS_PREALLOCATE 601,594 ms — background.
Real: LCK_M_U 61,185 ms / 3 waits; WRITELOG 49,094 ms / 3,350;
LCK_M_X 29,063 ms / 9. Lock waits = Sessions 11-14 practice.
Signal wait small = resource wait, not CPU queue.

## Practical 2 PostgreSQL
Wait snapshot before/after report: no rows, nothing active waiting.
pg_stat_statements top: UPDATE products SET unit_price=unit_price
WHERE product_id=$1 (deadlock practice, normalized parameter).
Next: pgAdmin/Neon dashboard monitoring queries, tool noise, filter out.
Total time = calls x mean; many small calls can beat one slow query.

## Shutdown
Win: separated background waits from real lock/log waits.
Gap: naming blocker DMV first try.
Next: Session 16.
