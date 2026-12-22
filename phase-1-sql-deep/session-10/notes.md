# Session 10 — CTEs and readability + Project 1 tune
Date worked: Mon 21 Dec 2026

## Practical 1
Nested vs CTE: same plan, same data, same cost everywhere. CTE = readability.

## Practical 2 Project 1 fix-2
Covering index ix_od_cover ON [Order Details](OrderID) INCLUDE (Quantity):
Order Details reads 145 -> 144, cost 54% -> 45%. Sort/other seek % rose (relative).
Helped a little; per-row seeks near minimum at this scale.

## Self-study
Q1 CTE totals above average — first AVG(Quantity) bug, fixed AVG(Total).
Q2: CTE prettier for complex joins/windows in one query; plan changes with recursive CTE, CTE used twice, MATERIALIZED.

## Shutdown
Win: spotted AVG bug fix. Gap: CTE plan-change cases. Next: Session 11.

## Extra tests
- Test 1: 1997 count above own average — GROUP BY only CustomerID for average; AVG *1.0 avoids truncation.
- Test 2: best year per product >500 — RANK rn=1 keeps ties; first version showed every year >500 (13 rows).
