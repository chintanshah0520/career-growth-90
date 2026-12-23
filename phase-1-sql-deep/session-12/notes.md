# Session 12 — Deadlocks + Isolation Levels, Part 1

Date: Tue 22 Dec 2026

## Deadlock experiment
- Window 1: held Product 1, wanted Product 2.
- Window 2: held Product 2, wanted Product 1.
- Result: Window 2 chosen deadlock victim (error 1205), Window 1 survived.

## Lock types (mini-block added at user request)
- S Shared: read. X Exclusive: write. U Update: plan to write.
- IS/IX Intent: table marker for row locks inside.
- Row / page / table granularity; many row locks can escalate to table.
- Plain SELECT: SQL Server short S lock; PostgreSQL no row lock.
- SELECT FOR UPDATE / UPDLOCK: locks rows for later update, held to COMMIT.
- UPDATE/DELETE: X row lock automatic both engines; PostgreSQL no hint needed.
- INSERT: row lock does not block; table lock (TABLOCKX / ACCESS EXCLUSIVE) does.
- Transaction needed so lock held across statements; autocommit releases immediately.

## Shutdown note
- Win: real deadlock produced, victim identified.
- Gap: isolation level names (dirty/nonrepeatable/phantom).
- Next: Session 13.
