# Session 25 — Production incident drill, consolidation
Date: Fri 1 Jan 2027
Started: Thu 31 Dec 2026

## Incident
Black Friday 11am, orders page times out, CPU normal, disk busy,
three reports running, deploy 10:30.

## First hour
1. Confirm scope/start time: page only or whole app, all users or some.
2. Active sessions/blocking: who waits, who blocks.
3. Top waits two snapshots: disk, lock, memory, CPU, network delta.
4. Three reports: query, duration, reads, rows, plan.
5. Deploy 10:30: query/index/table/statistics/parameter change.
6. Orders actual plan: estimated vs actual, scan/seek, join, lookup, spill, reads.
7. Data change: volume, status distribution, selectivity.
8. Index/statistics after plan evidence.
9. Safe mitigation: pause reports, rollback deploy, kill blocker only approved.
10. Communicate every 15 minutes: impact, evidence, action, next check.

## NOT do
Restart first, clear plan cache blindly, create index blindly,
update statistics blindly, kill sessions without owner/work knowledge.

## Real check SQL Server top waits
Top background waits: SOS_WORK_DISPATCHER, HADR_FILESTREAM_IOMGR_IOCOMPLETION,
SQLTRACE_INCREMENTAL_FLUSH_SLEEP, PWAIT_EXTENSIBILITY_CLEANUP_TASK,
PVS_PREALLOCATE.
Real waits: PAGEIOLATCH_SH 86417 ms / 37800 waits,
ASYNC_NETWORK_IO 17578 ms, MEMORY_ALLOCATION_EXT 11997 ms.
Lesson: cumulative waits since server start mislead; snapshot twice, use delta.

## Shutdown note
Done: incident list, real wait check, Q1 answer, Q2 completed.
Stuck: scope first before plan/index.
Next: save, commit, push, Done.
