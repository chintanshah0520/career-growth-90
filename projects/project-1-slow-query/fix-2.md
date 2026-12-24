# Project 1 — Fix 2
Date: Mon 21 Dec 2026, SQL Server Northwind
Test: CREATE NONCLUSTERED INDEX ix_od_cover ON [Order Details](OrderID) INCLUDE (Quantity);
Query: April 1998 report (178 rows, all seeks)
Result: Order Details reads 145 -> 144, cost 54% -> 45%. Sort/other seek % rose (relative to smaller total).
Helped: yes, a little. Per-row seeks near minimum at 830-row scale.
