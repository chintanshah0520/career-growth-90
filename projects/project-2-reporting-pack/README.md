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
