# Session 9 — Window functions, parts 1 and 2
Date worked: Sun 20 Dec 2026

## Practical
- ROW_NUMBER per customer, running Freight total, RANK products in category — Northwind both engines.
- Chinook: running invoice total per customer, rank tracks by quantity per album — both engines.
- Window vs self-join: same totals; self-join higher batch cost. Window better: one pass + sort; self-join work grows with square of rows.

## Self-study
- Q1 RANK freight inside customer correct first try.
- Q2 AVG OVER (PARTITION BY CategoryID) — ORDER BY inside OVER makes running average, removed.
- Window keeps 77 rows (average repeated per product); GROUP BY collapses to 1 row per category (8).

## Shutdown note
- Win: Q1 from blank correct.
- Gap: ORDER BY inside OVER changes meaning (running vs whole partition).
- Next: Session 10.
