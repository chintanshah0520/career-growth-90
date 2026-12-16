-- Session 4 self-study
-- ============================================================
-- Q1 (SQL Server, database Northwind)
-- Orders(OrderID PK, CustomerID FK to Customers.CustomerID, EmployeeID,
--        OrderDate, Freight, ShipCountry)
-- Indexes: clustered PK_Orders on OrderID; nonclustered on CustomerID
-- (holds CustomerID + OrderID), EmployeeID, OrderDate, ShippedDate,
-- ShipPostalCode. Many Orders belong to one Customer.
--
-- (a) Workload query — plan: Index Seek + Key Lookup per VINET row,
--     because the existing CustomerID index lacks OrderDate/Freight.
-- ============================================================
SELECT CustomerID, OrderDate, Freight FROM Orders
WHERE CustomerID = 'VINET';

-- (b) Covering index from blank:
CREATE NONCLUSTERED INDEX IX_Orders_CustomerID
ON dbo.Orders(CustomerID) INCLUDE (OrderDate, Freight);

-- (c) Re-run — plan: Index Seek, no lookup.
SELECT CustomerID, OrderDate, Freight FROM Orders
WHERE CustomerID = 'VINET';

-- (d) CustomerID is the key because the WHERE clause filters on it — the
--     engine seeks by it. OrderDate and Freight are display-only, so
--     they ride in INCLUDE. Filter column = key, display = INCLUDE.

-- ============================================================
-- Q2 (PostgreSQL, database Northwind)
-- orders(order_id PK, customer_id FK to customers.customer_id,
--        order_date, freight); index orders_pkey on order_id.
--
-- (a) Before + index:
-- ============================================================
EXPLAIN ANALYZE
SELECT customer_id, order_date, freight FROM orders
WHERE customer_id = 'VINET';

CREATE INDEX idx_orders_customer_id
ON orders(customer_id) INCLUDE (order_date, freight);

EXPLAIN ANALYZE
SELECT customer_id, order_date, freight FROM orders
WHERE customer_id = 'VINET';

-- (b) Before: Seq Scan. After: Index Scan.
-- (c) Syntax difference: lowercase underscore names; PostgreSQL writes
--     CREATE INDEX with no NONCLUSTERED keyword (every PostgreSQL index
--     is the nonclustered kind). INCLUDE (...) is identical both engines.

-- ============================================================
-- Q3: Does the Q1 index help SELECT * FROM Orders WHERE Freight > 100?
-- No. Freight is not the key column (only INCLUDE), so there is no
-- Freight order to seek in — the engine would scan the whole index
-- checking every value. SELECT * needs every column, which the index
-- does not hold, so matching rows would still need Key Lookups.
-- Scan + lookups loses; the engine uses the clustered index
-- (scan of the table itself) instead.
-- ============================================================
SELECT * FROM Orders WHERE Freight > 100;
