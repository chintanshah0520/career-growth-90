# Session 1 — Execution plans in both engines (Northwind)

## Q1 (SQL Server) — Germany orders, newest first
My query: SELECT OrderID, OrderDate, ShipCountry FROM Orders
WHERE ShipCountry = 'Germany' ORDER BY OrderDate DESC;

My prediction: Table Scan.
Actual plan: Clustered Index Scan (58%) + Sort (42%). 122 rows — correct count for Germany.

What I learned:
- My prediction was right in meaning: the whole table was read. The name is
  different because Orders HAS a clustered index (PK_Orders on OrderID) and in
  SQL Server the data lives inside the clustered index. "Table Scan" only
  appears for a heap (a table with no clustered index).
- Orders HAS an index on OrderDate, but it was NOT used:
  1. My filter was on ShipCountry, which is not in the OrderDate index.
     Using it would mean 830 lookups back to the table to check ShipCountry.
  2. The table is tiny (830 rows), so scan + sort was cheaper.
- Sorting does not automatically use an index. An index avoids a Sort only
  when the plan reads the rows THROUGH that index (rows then arrive already
  in that order). My rows arrived in OrderID order from the clustered index,
  so SQL Server added a Sort for OrderDate DESC.
- Rule: an index existing is not the same as the optimizer using it. It is
  used when the filter is on that column AND that route is cheaper than scanning.

## Q2 (PostgreSQL) — London customers and their order counts
My first query had a bug: I filtered on o.ship_country = 'London'.
London is a city, not a country — the query ran with no error but returned
0 rows. Fixed: filter on c.city = 'London' (the customer's city).

My prediction: 2 Seq Scans + grouping.
Actual plan (EXPLAIN ANALYZE), read bottom-up:
1. Seq Scan on customers with Filter city = 'London' → 6 rows kept, 85 removed.
2. Hash — the 6 London customers put in a hash table in memory.
3. Seq Scan on orders → all 830 rows.
4. Hash Join on customer_id → 46 rows (the 6 London customers have 46 orders).
5. HashAggregate, Group Key company_name → 6 rows out, one per customer.
Execution time: 0.345 ms. All pages were shared hits (memory, not disk).

What I learned:
- My prediction missed the JOIN operator: reading two tables is not a join,
  an operator has to match them. Postgres chose a Hash Join because there is
  no index on orders.customer_id and the customer list was tiny (6 rows).
- Grouping was a HashAggregate, not sort + group, because the rows arrived
  unordered from the hash join.
- Difference from Q1: SQL Server showed scan → sort; Postgres showed
  scan + scan → hash join → hash aggregate. Postgres chose hash operators
  because the tables are small and there is no index on the join column.

## Engine differences found today
- SQL Server Northwind columns: CustomerID, OrderDate (joined names).
  PostgreSQL Northwind columns: customer_id, order_date (underscore names),
  lowercase tables. Wrong name = error "column orders.customerid does not exist".
- SQL Server full read of Orders = Clustered Index Scan.
  PostgreSQL full read = Seq Scan.
