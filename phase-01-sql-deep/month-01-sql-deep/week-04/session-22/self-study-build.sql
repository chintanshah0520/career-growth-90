-- Session 22 Self-study
-- Plan date: Tue 29 Dec 2026

/* ============================================================
Q1 — PostgreSQL, database Northwind
Practice table orders_text_dates(order_id int,
order_date text, ship_country text).
Dates stored as text DD/MM/YYYY:
10248 04/07/1996 France
10249 05/07/1996 Germany
10251 15/01/1997 France
10252 02/02/1997 Belgium

Question:
Write one query, sort by order_date OR range filter,
whose result is wrong because date is text.
Show wrong output. Write fixed column type and format.
============================================================ */

DROP TABLE IF EXISTS orders_text_dates;
CREATE TABLE orders_text_dates (
    order_id int,
    order_date text,
    ship_country text
);
INSERT INTO orders_text_dates VALUES
(10248,'04/07/1996','France'),
(10249,'05/07/1996','Germany'),
(10251,'15/01/1997','France'),
(10252,'02/02/1997','Belgium');

-- My query:
select * from orders_text_dates order by order_date;

/* My wrong output:
10252  02/02/1997  Belgium
10248  04/07/1996  France
10249  05/07/1996  Germany
10251  15/01/1997  France

Why wrong:
Text sort compares day first, so 02/02/1997 comes before
1996 dates. Real date order should start 1996-07-04.

Fixed answer:
order_date should be date column type.
Fixed stored/input format YYYY-MM-DD,
example 1997-02-02.
Date type stores date value; display format can change.
*/

DROP TABLE orders_text_dates;

/* ============================================================
Q2 — PostgreSQL, database Northwind
Loaded tables:
customers(customer_id PK, company_name, contact_name,
          city, country)
orders(order_id PK, customer_id FK, employee_id FK,
       order_date, required_date, shipped_date, freight,
       ship_name, ship_city, ship_country)
Indexes:
pk_orders(order_id) unique btree PK
idx_orders_order_date(order_date)
idx_orders_customer_id(customer_id)
  INCLUDE(order_date,freight)

Question:
Copy single most expensive line exactly from EXPLAIN output.
Explain 3 lines: node, estimated vs actual rows,
why expensive.
============================================================ */

EXPLAIN (ANALYZE, BUFFERS)
SELECT c.company_name,
       COUNT(*) AS order_count,
       SUM(o.freight) AS total_freight
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.company_name
ORDER BY total_freight DESC;

/* My line:
->  Hash Join  (cost=32.57..33.71 rows=89 width=32)
    (actual time=0.625..0.688 rows=89.00 loops=1)

My explanation, sharpened:
1. Node is Hash Join.
2. Estimated rows 89, actual rows 89.
   32.57..33.71 is estimated cost.
   0.625..0.688 is actual time in ms.
3. Expensive because child work is inside total time:
   Partial HashAggregate cost=28.53..29.42 rows=89
   actual time=0.472..0.498, plus Seq Scan orders
   and Hash customers below it.
   Estimate exact, so Hash Join choice is good.
*/
