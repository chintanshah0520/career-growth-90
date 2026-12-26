/* Session 17 — Self-study questions with answers */

/* ============================================================
   Q1 Question

   Engine: SQL Server, database Northwind.

   Procedure:
   CREATE PROCEDURE dbo.usp_OrdersByCustomer @CustomerID nchar(5)
   AS
   BEGIN
       SET NOCOUNT ON;

       SELECT OrderID, OrderDate, Freight, ShipCountry
       FROM dbo.Orders
       WHERE CustomerID = @CustomerID
       ORDER BY OrderDate;
   END;

   Table:
   dbo.Orders
   (
       OrderID int PRIMARY KEY,
       CustomerID nchar(5) FOREIGN KEY -> dbo.Customers(CustomerID),
       EmployeeID int FOREIGN KEY -> dbo.Employees(EmployeeID),
       OrderDate datetime,
       RequiredDate datetime,
       ShippedDate datetime,
       ShipVia int,
       Freight money,
       ShipName nvarchar(40),
       ShipCity nvarchar(15),
       ShipCountry nvarchar(15)
   )

   Indexes that exist and matter:
   - Clustered, unique PRIMARY KEY on dbo.Orders (OrderID).
   - Nonclustered, non-unique IX_Orders_CustomerID
     ON dbo.Orders (CustomerID) INCLUDE (OrderDate, Freight).
   - Nonclustered, non-unique ix_orders_required_cover
     ON dbo.Orders (RequiredDate)
     INCLUDE (OrderDate, Freight, ShipName, CustomerID).

   Observed:
   - CENTC, 1 order: estimated 1, actual 1,
     Nested Loops + Index Seek + Key Lookup, reads 4.
   - SAVEA, 31 orders, cached plan: estimated 1, actual 31,
     Nested Loops + Index Seek + Key Lookup, reads 64.
   - SAVEA with WITH RECOMPILE: estimated 31, actual 31,
     Index Scan + Sort, reads 22.
   - Total Orders rows: 830.

   Write:
   1. Problem name, one line.
   2. Why it happens, 3 lines, using estimated rows, actual rows,
      plan shape and reads.
   3. Two safe production fixes.
   4. Cost or trade-off of each fix.
   ============================================================ */

/* Q1 Answer

   Problem name:
   Parameter sniffing, also called a parameter-sensitive plan problem.

   Why:
   1. First run with CENTC compiled a plan for 1 row:
      Index Seek plus Key Lookup, and SQL Server cached that plan.
   2. SAVEA reused the cached CENTC plan, so estimate stayed 1
      while actual rows were 31, causing 31 lookups and 64 reads.
   3. Seek plus lookup is cheap for 1 row but expensive for many rows;
      WITH RECOMPILE compiled for SAVEA's 31 rows and reads fell to 22.

   Fix 1:
   Use OPTION (RECOMPILE) in the procedure query, or WITH RECOMPILE
   when executing it, so each value gets a fresh plan.

   Cost/trade-off:
   Extra compile CPU on every execution and no plan-cache reuse.
   Good for infrequent or very uneven reports, risky for very frequent calls.

   Fix 2:
   Create a covering index that works well for both small and big customers:

   CREATE INDEX IX_Orders_CustomerID_OrderDate_Cover
   ON dbo.Orders (CustomerID, OrderDate)
   INCLUDE (Freight, ShipCountry);

   OrderID is carried as the clustered key.
   This gives seek in OrderDate order with no Key Lookup and no Sort.

   Cost/trade-off:
   Extra storage and slower inserts/updates on Orders.
   Check whether it can replace the older IX_Orders_CustomerID
   instead of keeping both.
*/

/* ============================================================
   Q2 Question

   Engine: SQL Server, database Northwind.
   Same procedure, same table, same indexes and same observed
   results as Q1.

   A team proposes clearing the whole SQL Server plan cache
   every hour when this procedure becomes slow.

   Write in 2 lines:
   Why is clearing the plan cache every hour not a real fix?
   ============================================================ */

/* Q2 Answer

   1. Clearing the whole plan cache forces every query on the server,
      not only this procedure, to recompile on next execution,
      costing extra CPU and slowing other work.

   2. It only resets the problem temporarily: if a small customer
      such as CENTC runs first again, its plan is cached again and
      SAVEA becomes slow again, so the root cause is not fixed.
*/
