-- SQL Server top waits (idle filtered, full list in plan Session 15)
SELECT TOP 10 wait_type, waiting_tasks_count, wait_time_ms, signal_wait_time_ms
FROM sys.dm_os_wait_stats
WHERE wait_type NOT IN ('SLEEP_TASK','LAZYWRITER_SLEEP','LOGMGR_QUEUE',
  'REQUEST_FOR_DEADLOCK_SEARCH','RESOURCE_QUEUE','SERVER_IDLE_CHECK',
  'SLEEP_SYSTEMTASK','WAITFOR','XE_TIMER_EVENT','CHECKPOINT_QUEUE',
  'DIRTY_PAGE_POLL','HADR_WORK_QUEUE','SQLTRACE_BUFFER_FLUSH',
  'BROKER_TASK_STOP','CLR_AUTO_EVENT','CLR_MANUAL_EVENT',
  'DISPATCHER_QUEUE_SEMAPHORE','FT_IFTS_SCHEDULER_IDLE_WAIT',
  'KSOURCE_WAKEUP','ONDEMAND_TASK_QUEUE','SLEEP_BPOOL_FLUSH',
  'SLEEP_DBSTARTUP','SLEEP_DCOMSTARTUP','SLEEP_MASTERDBREADY',
  'SLEEP_MASTERMDREADY','SLEEP_MASTERUPGRADED','SLEEP_MSDBSTARTUP',
  'SLEEP_TEMPDBSTARTUP','SNI_HTTP_ACCEPT','SP_SERVER_DIAGNOSTICS_SLEEP',
  'SQLTRACE_INCREMENTAL_FLUSH_SLEEP','WAIT_FOR_RESULTS',
  'WAITFOR_TASKSHUTDOWN','XE_DISPATCHER_JOIN','XE_DISPATCHER_WAIT',
  'BROKER_EVENTHANDLER','BROKER_TO_FLUSH','QDS_PERSIST_TASK_MAIN_LOOP_SLEEP',
  'QDS_ASYNC_QUEUE','REDO_THREAD_PENDING_WORK','PREEMPTIVE_OS_FLUSHFILEBUFFERS')
ORDER BY wait_time_ms DESC;

-- Blocker check
SELECT session_id, blocking_session_id, wait_type, wait_time, status
FROM sys.dm_exec_requests WHERE blocking_session_id <> 0;

-- Heavy report SQL Server Northwind
SELECT c.Country, COUNT(*) AS order_count, SUM(o.Freight) AS total_freight
FROM dbo.Customers c
JOIN dbo.Orders o ON o.CustomerID = c.CustomerID
JOIN dbo.[Order Details] od ON od.OrderID = o.OrderID
GROUP BY c.Country ORDER BY total_freight DESC;

-- PostgreSQL wait snapshot
SELECT wait_event_type, wait_event, COUNT(*) AS sessions
FROM pg_stat_activity
WHERE state = 'active' AND wait_event IS NOT NULL
GROUP BY wait_event_type, wait_event ORDER BY sessions DESC;

-- Heavy report PostgreSQL
SELECT c.country, COUNT(*) AS order_count, SUM(o.freight) AS total_freight
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
JOIN order_details od ON od.order_id = o.order_id
GROUP BY c.country ORDER BY total_freight DESC;

-- PostgreSQL slowest queries (Neon)
SELECT query, calls, total_exec_time, mean_exec_time
FROM pg_stat_statements ORDER BY total_exec_time DESC LIMIT 10;
