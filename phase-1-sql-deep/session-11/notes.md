# Session 11 — Transactions, Locking and Blocking

Date: Tue 22 Dec 2026

## Experiment
- Window 1: BEGIN TRANSACTION, UPDATE Products ProductID = 1, left open.
- Window 2: same UPDATE — waited (blocking).
- Window 1: ROLLBACK — Window 2 completed.
- sp_who2 after rollback: SPID 159 / 160 sleeping, no BlkBy.

## Key points
- Transaction: statements as one unit, all succeed or all undo.
- COMMIT: saves permanently, releases locks.
- ROLLBACK: reverts, releases locks.
- Blocking: exclusive row lock held by Window 1.

## Shutdown note
- Win: blocking seen live.
- Gap: deadlock (next session).
- Next: Session 12.
