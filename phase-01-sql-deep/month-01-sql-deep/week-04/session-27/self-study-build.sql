-- Session 27 self-study questions with answers

-- Q1 Rewrite Task4 monthly running total.
-- Tables Orders(OrderID PK, CustomerID FK, OrderDate, Freight)
-- [Order Details](OrderID+ProductID PK, UnitPrice, Quantity, Discount)
-- Answer query in queries.sql Task4.
-- Rows Jul1996 27861.8949737549 running same;
-- Aug1996 25485.2749700546 running53347.1699438095;
-- Sep1996 26381.3999729156 running79728.5699167252;
-- May1998 18333.6305427551 running1265793.03961849.
-- Gap: missing final ORDER BY; window order year+month, not month name.

-- Q2 Rewrite Task6 plan reading.
-- Tables customers(customer_id PK, company_name), orders(order_id PK, customer_id FK)
-- Answer: Sort cost35.85..36.07 actual1.138..1.144 loops1.
-- Why: Finalize HashAggregate child of Sort; below Hash Join,
-- Partial HashAggregate, Seq orders830, Seq customers91.
-- Sort total includes child work. Estimates89/89 exact, execution1.290ms.
-- Gap: wrong information before, missing index and loops none.
