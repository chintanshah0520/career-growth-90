# Project 2 — Reporting Pack

## Data loaded
Olist loaded into SQL Server database `olist` on 27 Dec 2026.
Counts: customers 99,441; orders 99,441; order_items 112,650;
order_payments 103,886; order_reviews 99,224; products 32,951;
sellers 3,095; geolocation 1,000,163; category_translation 72.

## Reports completed Session 19
Report 1: Monthly sales totals, 1997, SQL Server and PostgreSQL Northwind.
Report 2: Top 10 customers by total value with RANK, both engines.
Report 3: Employee order count and percentage, both engines.

## Results
Report 1 Jan-Mar order counts: 33, 29, 30.
Report 2 top customer: QUICK, 28 orders, about 110,277.30.
Report 3 top employee: Margaret Peacock, 156 orders, 18.80%.

## Import notes
Allow Nulls true for all Olist CSV columns during load.
Geolocation NULL lat 1,336, NULL lng 3.
Products numeric columns INT, not smallint.

## Reports completed Session 24
Report 4: Products never ordered, LEFT JOIN and NOT EXISTS, both engines.
Report 5: Monthly totals with running total, both engines.
Report 6: Top customer per ShipCountry with RANK, both engines.

## Results Session 24
Report 4 result: 0 rows both engines.
Report 5 last row: May 1998 month 18,333.63, running 1,265,793.04.
Report 6 result: 21 rows both engines. Austria top ERNSH, 104,874.98.

## Engine notes
SQL Server plan window work: Segment and Sequence Project.
PostgreSQL plan window work: WindowAgg.
Date parts: SQL Server YEAR/MONTH, PostgreSQL EXTRACT.
Names: SQL Server [Order Details], PostgreSQL order_details.
