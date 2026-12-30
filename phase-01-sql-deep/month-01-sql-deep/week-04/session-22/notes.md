# Session 22 — Data types done right + EXPLAIN, deeper

Plan date: Tue 29 Dec 2026
Started: Tue 29 Dec 2026
Finished work: Wed 30 Dec 2026 early

## Main lesson
Wrong data type can give wrong answer silently.
Date as text sorts/compares as text, not date.
Money as float/double can hide rounding error.
Use date for dates, numeric/decimal for money, int for ids,
proper length text for codes/names.

## Practical 1 — PostgreSQL Northwind, lazy vs right types
Practice tables: orders_lazy_types, orders_right_types.
Range filter:
- Lazy text order_date >= '01/01/1997': 4 rows, wrong.
- Right date order_date >= '1997-01-01': 1 row, correct.
Money sum:
- Lazy double precision SUM(freight): 151.16 displayed.
- Right numeric(10,2) SUM(freight): 151.16.
Float error hidden by display rounding in this small test.
Numeric still safe money type because exact decimal.

## Practical 2 — SQL Server Northwind, lazy vs right types
Practice tables: dbo.OrdersLazyTypes, dbo.OrdersRightTypes.
Sort lazy:
10248 04/07/1996
10249 05/07/1996
10250 08/07/1996
10251 15/01/1997
Sort right:
10248 1996-07-04
10249 1996-07-05
10250 1996-07-08
10251 1997-01-15
Both sort orders same by luck: text days 04, 05, 08, 15
happen to sort in date order.
Range filter:
- Lazy text OrderDate >= '01/01/1997': 4 rows, wrong.
- Right date OrderDate >= '1997-01-01': 1 row, correct.
Money sum:
- Lazy float SUM(Freight): 151.16 displayed.
- Right decimal(10,2) SUM(Freight): 151.16.

## Practical 3 — PostgreSQL EXPLAIN Northwind
Query: company order count + total freight, biggest first.
Plan:
Sort cost=38.15..38.37 rows=89 actual rows=89
actual time=4.606..4.612 loops=1
Sort Method quicksort Memory 29kB
Buffers shared hit=3 read=16
Finalize HashAggregate rows=89 actual=89
Hash Join rows=89 actual=89
Partial HashAggregate Group Key o.customer_id rows=89 actual=89
Seq Scan orders rows=830 actual=830 Buffers shared read=14
Seq Scan customers rows=91 actual=91 Buffers shared read=2
Planning Time 13.707 ms
Execution Time 4.716 ms

Reading:
- Estimates exact everywhere.
- Query needs all orders/customers, Seq Scan correct.
- Partial HashAggregate groups orders by customer_id first.
- Hash Join brings company_name.
- Sort itself small; child work inside total time.
- Buffers read means pages not in shared buffers first run.

## Practical 4 — PostgreSQL EXPLAIN Pagila
Top film: CAT CONEHEADS, 122 rentals, 640.78 revenue.
Second: WIFE TURN, 104 rentals, 587.96.
Third: TORQUE BOUND, 101 rentals, 567.98.

Indexes found:
film: film_fulltext_idx gist(fulltext),
film_pkey btree(film_id),
idx_fk_language_id btree(language_id),
idx_fk_original_language_id btree(original_language_id),
idx_title btree(title)
inventory: idx_store_id_film_id btree(store_id, film_id),
inventory_pkey btree(inventory_id)
payment: payment_pkey btree(payment_date, payment_id),
payment_uuid_key btree(uuid, payment_date)
rental: idx_fk_inventory_id btree(inventory_id),
idx_unq_rental_rental_date_inventory_id_customer_id
  btree(rental_date, inventory_id, customer_id),
rental_pkey btree(rental_id),
rental_uuid_key btree(uuid)

Plan reading:
- Payment partitioned by month. Append reads 55 partitions,
  51,061 payment rows.
- Planner estimate badly wrong:
  Partial HashAggregate estimated 200 rows, actual 51,056.
  Final groups estimated 200, actual 958 titles.
- Because estimate small, planner chose Nested Loop +
  Index Scan repeated 51,056 times:
  rental_pkey loops=51056,
  inventory_pkey loops=51056,
  film_pkey loops=51056.
- Buffers huge: shared hit=455865 read=1463,
  temp read=754 written=917.
- HashAggregate spill: Batches 5, Disk Usage 1584kB.
- Sort by title spill: external merge, Disk 5048kB.
- Planning Time 338.450 ms.
- Execution Time 1241.963 ms.

Difference from Northwind:
Northwind estimates exact, Hash Join/HashAggregate,
execution 4.716 ms, no spill.
Pagila estimate wrong, Nested Loop index scans repeated,
spills, execution 1241.963 ms.
Lesson: index scan per row good for few rows,
bad when estimate misses and loops 51,056 times.
Estimate drives join choice.

## Practical 5 — SQL Server actual plan Northwind
Same company order count + total freight query.
- Index Seek cost 58%.
- Estimated rows 830, actual rows 830.
- Join type Inner.
- Aggregate type Stream Aggregate.
- Sort operator yes.
Difference: SQL Server used ordered index access +
Stream Aggregate. PostgreSQL used Seq Scan +
HashAggregate. Both estimates exact on Northwind.

## Self-study summary
Q1 text date sort wrong:
10252 02/02/1997 Belgium first,
then 1996 rows. Fixed type date, format YYYY-MM-DD.
Q2 Hash Join line explained:
estimated rows 89, actual rows 89,
child Partial HashAggregate/Seq Scan work inside total time.
Cost numbers are planner cost, actual time numbers are ms.

## Cleanup
Drop practice tables after saving:
PostgreSQL orders_lazy_types, orders_right_types,
orders_text_dates.
SQL Server dbo.OrdersLazyTypes, dbo.OrdersRightTypes.

## Shutdown note
1 win: Pagila plan showed estimate error causing nested loop loops and spill.
1 gap: cost vs rows vs actual time must be read separately in plan line.
Next first task: Session 23 slow-query hunt drill.
