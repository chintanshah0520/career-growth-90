-- Session 21 — Weekly brush-up 3
-- Plan date: Mon 28 Dec 2026
-- Started: Sun 27 Dec 2026
-- Finished work: R1-R3, Timed 1-5

/* ============================================================
R1 — Anti-patterns, SQL Server, database Northwind
Loaded real tables:
dbo.Orders(OrderID PK, CustomerID FK, EmployeeID FK, OrderDate,
           RequiredDate, ShippedDate, ShipVia FK, Freight,
           ShipName, ShipCity, ShipCountry)
dbo.Products(ProductID PK, ProductName, SupplierID FK,
             CategoryID FK, UnitPrice, UnitsInStock, Discontinued)

Rewrite 1: function on OrderDate -> date range.
Use ISO dates. Range can seek when selective enough.
1996 result is large share, so scan may still be cheapest.
============================================================ */
SELECT OrderID, OrderDate, ShipCountry
FROM dbo.Orders
WHERE OrderDate >= '1996-01-01'
  AND OrderDate <  '1997-01-01';

/* Rewrite 2: leading wildcard.
LIKE '%chai%' means contains. Normal B-tree cannot seek because
starting characters are unknown.
LIKE 'Chai%' means starts-with and can seek, but meaning changes.
True contains needs scan, full-text, or trigram-style index.
*/
SELECT ProductID, ProductName
FROM dbo.Products
WHERE ProductName LIKE 'Chai%';

/* ============================================================
R1 — Anti-patterns, PostgreSQL, database Northwind
Loaded real tables:
orders(order_id PK, customer_id FK, employee_id FK, order_date,
       required_date, shipped_date, freight, ship_name,
       ship_city, ship_country)
products(product_id PK, product_name, supplier_id FK,
         category_id FK, unit_price, units_in_stock, discontinued)
============================================================ */
SELECT order_id, order_date, ship_country
FROM orders
WHERE order_date >= DATE '1996-01-01'
  AND order_date <  DATE '1997-01-01';

/* PostgreSQL LIKE is case-sensitive.
'chai%' returned 0 rows. Product name is Chai.
Starts-with form below can use suitable index, but meaning changes
from contains to starts-with. */
SELECT product_id, product_name
FROM products
WHERE product_name LIKE 'Chai%';

/* ============================================================
R2 — Parameter sniffing, words answer

Cached plan, not cached memory.
First parameter value compiles plan. Later values reuse cached plan.
Small-value seek + lookup plan can be bad for large value.
First checks:
1. Parameter values used fast vs slow.
2. Estimated rows vs actual rows.
3. Slow value WITH RECOMPILE to prove plan choice problem.
CPU high is symptom, not first proof.
Restart/cache clear is temporary; next first value can cache bad plan again.

My proof:
CENTC cached: estimated 1, actual 1, reads 4.
SAVEA cached: estimated 1, actual 31, reads 64.
SAVEA WITH RECOMPILE: estimated 31, actual 31, reads 22.
============================================================ */

/* ============================================================
R3 — JSONB, PostgreSQL, database Northwind
Practice-created table:
events(id int, payload jsonb)
Rows:
1 {"type":"refund","amount":50}
2 {"type":"sale","amount":80}
3 {"type":"refund","amount":25}
4 {"channel":"web"}

Question: show refund rows and create matching expression index.
============================================================ */
SELECT *
FROM events
WHERE payload ->> 'type' = 'refund';

CREATE INDEX idx_payload_type
ON events ((payload ->> 'type'))
INCLUDE (id);

/* Expression index matches payload ->> 'type' exactly.
INCLUDE(id) is optional here. SELECT * still needs payload from heap. */

/* ============================================================
Timed 1 — SQL Server, database Northwind
Question: total freight per ShipCountry, only total above 1000,
biggest total first.
My answer:
============================================================ */
WITH total_freight AS (
    SELECT ShipCountry, SUM(Freight) AS tot_freight
    FROM dbo.Orders
    GROUP BY ShipCountry
)
SELECT ShipCountry, tot_freight
FROM total_freight
WHERE tot_freight > 1000
ORDER BY tot_freight DESC;

/* Direct GROUP BY + HAVING SUM(Freight) > 1000 also valid. */

/* ============================================================
Timed 2 — PostgreSQL, database Northwind
Question: number each customer's orders by date, oldest = 1.
My answer, with order_id tie-breaker added for stable numbering:
============================================================ */
SELECT
    customer_id,
    order_id,
    order_date,
    ROW_NUMBER() OVER (
        PARTITION BY customer_id
        ORDER BY order_date, order_id
    ) AS rn
FROM orders
ORDER BY customer_id, order_date, order_id;

/* ============================================================
Timed 3 — Covering index, words answer

Query:
SELECT OrderID, ProductID, Quantity
FROM dbo.[Order Details]
WHERE OrderID = 10248;

Index:
ix_od_cover ON dbo.[Order Details](OrderID) INCLUDE(Quantity)
nonclustered.
Leaf also carries ProductID from clustered PK (OrderID, ProductID).

Answer:
INCLUDE(Quantity) stores Quantity in nonclustered index leaf.
Without it, engine finds matching OrderID rows in nonclustered index,
then lookup into clustered index for Quantity for each matching row.
With INCLUDE, OrderID, ProductID, Quantity are all in index leaf.
Query is covered, lookup removed.
Key columns searchable/ordered. INCLUDE columns stored, not ordered.
============================================================ */

/* ============================================================
Timed 4 — PostgreSQL locking, words answer

Session A begins transaction, updates product_id=1, not committed.
Session B updates same row.
Session C plain SELECT same row.

Answer:
Session B waits for Session A.
Session C reads without waiting.
Session C sees old committed value, not Session A uncommitted value.
Reason: PostgreSQL MVCC reader uses committed snapshot.
============================================================ */

/* ============================================================
Timed 5 — PostgreSQL JSONB, database Northwind
Earlier practice-created table:
order_notes(order_id int, note jsonb)
GIN index: idx_order_notes_note_gin(note)
Rows:
10248 phone/high
10249 web/low
10250 web/high/coupon SAVE10
10251 store
10252 phone/medium

Question: show rows where channel is web.
My answer:
============================================================ */
SELECT *
FROM order_notes
WHERE note ->> 'channel' = 'web';

/* Other way, containment, GIN-friendly: */
SELECT order_id, note
FROM order_notes
WHERE note @> '{"channel":"web"}'::jsonb;

/* ?| checks any listed key exists. It does not check value. */
SELECT order_id, note
FROM order_notes
WHERE note ?| array['coupon','priority'];

/* ?& checks all listed keys exist. It does not check values. */
SELECT order_id, note
FROM order_notes
WHERE note ?& array['channel','priority'];
