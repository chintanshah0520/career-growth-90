# Session 19 — Project 2 starts: reporting pack
Plan date: Sat 26 Dec 2026
Started: Sun 27 Dec 2026

## Olist SQL Server load
Database: olist
- category_translation: 72
- customers: 99,441
- geolocation: 1,000,163
- order_items: 112,650
- order_payments: 103,886
- order_reviews: 99,224
- orders: 99,441
- products: 32,951
- sellers: 3,095

Import lessons:
- Set Allow Nulls = true for every CSV column during load.
- geolocation_lat/lng blanks loaded as NULL: lat NULL 1,336; lng NULL 3; total dropped cells 1,339.
- Wizard guessed product_weight_g as smallint; value 40,425 overflowed. Product numeric columns must be INT.
- CSV spelling product_name_lenght and product_description_lenght kept exact.

## Report 1 — Monthly sales totals, 1997
Both engines same order counts.
Jan: 33 orders, about 61,258.07
Feb: 29 orders, about 38,483.63
Mar: 30 orders, about 38,547.22
Tiny total difference between engines is floating-point rounding.

## Report 2 — Top 10 customers by total value
Top 3 both engines:
1 QUICK QUICK-Stop, 28 orders, about 110,277.30
2 ERNSH Ernst Handel, 30 orders, about 104,874.98
3 SAVEA Save-a-lot Markets, 31 orders, about 104,361.95

## Report 3 — Employee order count and percentage
Top 3 both engines:
4 Peacock, Margaret, 156, 18.80%
3 Leverling, Janet, 127, 15.30%
1 Davolio, Nancy, 123, 14.82%

## Shutdown note
Finished: Olist loaded into SQL Server; Reports 1-3 run both engines.
Pending: save files, commit, push.
Decision: Northwind Reports 1-3 completed as written; Olist loaded for Project 2.
