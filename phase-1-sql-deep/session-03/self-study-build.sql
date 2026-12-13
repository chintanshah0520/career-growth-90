-- Session 3 self-study
-- ============================================================
-- Q1: Order_Details(OrderID, ProductID, UnitPrice, Quantity, Discount)
--   OrderID is a foreign key to Orders.OrderID.
--   ProductID is a foreign key to Products.ProductID.
--   One order has many lines; one product is on many orders.
--   PostgreSQL: order_details(order_id, product_id, unit_price,
--   quantity, discount), same two foreign keys.
--
-- (a) Clustered key: OrderID + ProductID together.
--     The pair is unique (one product appears once per order), and the
--     clustered key is the table's physical order, so all lines of one
--     order sit together on the same pages.
-- (b) For "all order lines for ProductID 31": nonclustered index on
--     ProductID, covering the display columns with INCLUDE.
--     OrderID does not need to be in INCLUDE: every nonclustered index
--     already carries the clustered key (OrderID, ProductID) in its
--     leaf pages.
-- (c) ProductID alone cannot be the clustered key: it repeats across
--     many orders, so it cannot identify a line by itself; and a table
--     has only ONE clustered index (one physical order), already used
--     for OrderID + ProductID. Sorting by ProductID instead would
--     scatter each order's lines all over the table.
-- ============================================================
CREATE NONCLUSTERED INDEX IX_Order_Details_ProductID
ON Order_Details(ProductID)
INCLUDE (UnitPrice, Quantity, Discount);

-- The query it serves:
SELECT OrderID, ProductID, UnitPrice, Quantity, Discount
FROM Order_Details
WHERE ProductID = 31;

-- ============================================================
-- Q2: Employees(EmployeeID, LastName, FirstName, Title, City, Country)
--   EmployeeID is the primary key.
--   PostgreSQL: employees(employee_id, last_name, first_name, title,
--   city, country), employee_id is the primary key.
--
-- (a) Nonclustered index for "find employees by LastName":
-- ============================================================
CREATE NONCLUSTERED INDEX IX_Employees_LastName
ON Employees(LastName);

-- (b) If FirstName and City are not in the index, the engine must do a
--     Key Lookup for each matching row: take the EmployeeID from the
--     index and go back to the clustered index to fetch FirstName and
--     City — one extra trip per row.
--     Fix: INCLUDE (FirstName, City) makes the index covering:
CREATE NONCLUSTERED INDEX IX_Employees_LastName_Covering
ON Employees(LastName)
INCLUDE (FirstName, City);

-- (c) PostgreSQL form (lowercase underscore names):
CREATE INDEX idx_employees_last_name ON employees(last_name);
