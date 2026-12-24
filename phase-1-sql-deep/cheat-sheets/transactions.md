# Transactions, Locking, Isolation

## Transaction
- BEGIN...COMMIT = one unit, all or nothing. ROLLBACK undoes.
- Autocommit: each statement own transaction, locks release at statement end.
- Open transaction holds locks + old row versions. Long transaction = blocking + bloat. Keep short, no user wait inside.

## ACID
- Atomicity: all or none, rollback/undo.
- Consistency: constraints + app rules valid before/after. DB enforces only declared constraints.
- Isolation: concurrent transactions interfere only as level allows.
- Durability: COMMIT survives crash, write-ahead log flushed first.

## Locks
- S Shared read, X Exclusive write, U Update (will write), IS/IX intent table markers.
- Row/page/table granularity; escalation many row locks -> table lock.
- UPDATE/DELETE: X row lock automatic both engines, held to COMMIT.
- Plain SELECT: SQL Server short S lock (Read Committed), reader waits behind X. PostgreSQL no row lock, MVCC old committed version, reader never waits.
- SELECT FOR UPDATE (PG) / WITH (UPDLOCK,ROWLOCK) (SQL): lock now for later update. Use only read-decide-update in app; direct UPDATE better performance.
- SKIP LOCKED (PG) / READPAST (SQL): job queue pattern, take next unlocked row.
- Table lock TABLOCKX / LOCK TABLE ACCESS EXCLUSIVE: blocks inserts too, heavy, rare.
- Row lock does not block INSERT of new row.
- Blocking chain: find head blocker sp_who2 / pg_stat_activity + pg_locks; contact owner before KILL. KILL = rollback, can take long.

## Deadlock
- Cycle: A holds 1 wants 2, B holds 2 wants 1. Blocking alone is not deadlock.
- DB detects wait-for cycle, picks victim (error 1205 SQL / 40P01 PG), rolls back, other continues. App must retry victim.
- Prevent: same table/row access order everywhere, short transactions, index so fewer rows locked, lower isolation where safe.

## Anomalies
- Dirty read: uncommitted data seen.
- Nonrepeatable read: same row, two reads, committed change between.
- Phantom: same query, new rows appear second run.
- Lost update: two read-modify-write, one overwrites other.
- Write skew: two check condition, write different rows, together break rule.

## Isolation levels
- Read Uncommitted (SQL only): dirty allowed. Dashboard only if wrong data acceptable.
- Read Committed (default both): no dirty. Nonrepeatable + phantom allowed. PG new snapshot per statement.
- Repeatable Read: no dirty/nonrepeatable. SQL phantom allowed; PG phantom prevented, snapshot whole transaction, update conflict can abort.
- Serializable: as if alone, prevents write skew. Slowest, retries needed. PG SSI abort possible.
- Snapshot (SQL): version store reads, no reader blocking, update conflict error.
- Choice: dashboard Read Committed; money transfer Serializable + atomic guarded UPDATE; same total twice Repeatable Read/Snapshot.

## MVCC
- Update creates new row version, old kept for readers. Readers see snapshot version.
- Readers never block writers, writers never block readers (PG). Writers block writers same row.
- Old versions cleaned by VACUUM (PG). Long transaction stops cleanup = bloat.
- Lost update fix order: atomic UPDATE with guard > FOR UPDATE lock > Serializable+retry.
