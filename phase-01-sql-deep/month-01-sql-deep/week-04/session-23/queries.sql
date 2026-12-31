-- Session 23 queries
-- Part 1 SQL Server Northwind
SELECT OrderID, OrderDate, ShipCountry FROM dbo.Orders WHERE YEAR(OrderDate)=1997;
SELECT OrderID, OrderDate, ShipCountry FROM dbo.Orders WHERE OrderDate>='1997-01-01' AND OrderDate<'1998-01-01';
SELECT * FROM dbo.Orders WHERE ShipCountry='Germany' ORDER BY Freight DESC;
SELECT OrderID, OrderDate, Freight FROM dbo.Orders WHERE ShipCountry='Germany' ORDER BY Freight DESC;
SELECT o.OrderID,o.OrderDate,od.ProductID,od.Quantity FROM dbo.Orders o JOIN dbo.[Order Details] od ON od.OrderID=o.OrderID WHERE YEAR(o.OrderDate)=1997 AND od.Quantity>20;
SELECT o.OrderID,o.OrderDate,od.ProductID,od.Quantity FROM dbo.Orders o JOIN dbo.[Order Details] od ON od.OrderID=o.OrderID WHERE o.OrderDate>='1997-01-01' AND o.OrderDate<'1998-01-01' AND od.Quantity>20;

-- Part 2 PostgreSQL Northwind
EXPLAIN (ANALYZE, BUFFERS) SELECT order_id,order_date,ship_country FROM orders WHERE EXTRACT(YEAR FROM order_date)=1997;
EXPLAIN (ANALYZE, BUFFERS) SELECT order_id,order_date,ship_country FROM orders WHERE order_date>='1997-01-01' AND order_date<'1998-01-01';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM orders WHERE ship_country='Germany' ORDER BY freight DESC;
EXPLAIN (ANALYZE, BUFFERS) SELECT order_id,order_date,freight FROM orders WHERE ship_country='Germany' ORDER BY freight DESC;
EXPLAIN (ANALYZE, BUFFERS) SELECT o.order_id,o.order_date,od.product_id,od.quantity FROM orders o JOIN order_details od ON od.order_id=o.order_id WHERE EXTRACT(YEAR FROM o.order_date)=1997 AND od.quantity>20;
EXPLAIN (ANALYZE, BUFFERS) SELECT o.order_id,o.order_date,od.product_id,od.quantity FROM orders o JOIN order_details od ON od.order_id=o.order_id WHERE o.order_date>='1997-01-01' AND o.order_date<'1998-01-01' AND od.quantity>20;

-- Part 3 PostgreSQL Bookings
EXPLAIN (ANALYZE, BUFFERS) SELECT flight_id,flight_no,scheduled_departure FROM bookings.flights WHERE EXTRACT(YEAR FROM scheduled_departure)=2017;
EXPLAIN (ANALYZE, BUFFERS) SELECT flight_id,flight_no,scheduled_departure FROM bookings.flights WHERE scheduled_departure>='2017-01-01' AND scheduled_departure<'2018-01-01';
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM bookings.ticket_flights WHERE fare_conditions='Business' ORDER BY amount DESC LIMIT 100;
EXPLAIN (ANALYZE, BUFFERS) SELECT ticket_no,flight_id,amount FROM bookings.ticket_flights WHERE fare_conditions='Business' ORDER BY amount DESC LIMIT 100;
EXPLAIN (ANALYZE, BUFFERS) SELECT t.passenger_name,tf.flight_id,tf.amount FROM bookings.tickets t JOIN bookings.ticket_flights tf ON tf.ticket_no=t.ticket_no WHERE tf.fare_conditions='Business';
EXPLAIN (ANALYZE, BUFFERS) WITH business_class AS (SELECT ticket_no,flight_id,amount FROM bookings.ticket_flights WHERE fare_conditions='Business') SELECT t.passenger_name,bc.flight_id,bc.amount FROM bookings.tickets t JOIN business_class bc ON bc.ticket_no=t.ticket_no;

-- Part 4 SQL Server AdventureWorks corrected years
SELECT YEAR(OrderDate) AS order_year,COUNT(*) AS orders_count,MIN(OrderDate) AS first_order,MAX(OrderDate) AS last_order FROM Sales.SalesOrderHeader GROUP BY YEAR(OrderDate) ORDER BY order_year;
SELECT SalesOrderID,OrderDate,TotalDue FROM Sales.SalesOrderHeader WHERE YEAR(OrderDate)=2024;
SELECT SalesOrderID,OrderDate,TotalDue FROM Sales.SalesOrderHeader WHERE OrderDate>='2024-01-01' AND OrderDate<'2025-01-01';
CREATE NONCLUSTERED INDEX IX_SalesOrderHeader_OrderDate_TotalDue ON Sales.SalesOrderHeader(OrderDate) INCLUDE(TotalDue);
SELECT * FROM Sales.SalesOrderDetail WHERE ProductID=870 ORDER BY UnitPrice DESC;
SELECT SalesOrderID,ProductID,OrderQty,UnitPrice FROM Sales.SalesOrderDetail WHERE ProductID=870 ORDER BY UnitPrice DESC;
CREATE NONCLUSTERED INDEX IX_SalesOrderDetail_ProductID_Cover ON Sales.SalesOrderDetail(ProductID,UnitPrice DESC) INCLUDE(OrderQty);
SELECT h.SalesOrderID,h.OrderDate,d.ProductID,d.OrderQty FROM Sales.SalesOrderHeader h JOIN Sales.SalesOrderDetail d ON d.SalesOrderID=h.SalesOrderID WHERE YEAR(h.OrderDate)=2024 AND d.OrderQty>5;
SELECT h.SalesOrderID,h.OrderDate,d.ProductID,d.OrderQty FROM Sales.SalesOrderHeader h JOIN Sales.SalesOrderDetail d ON d.SalesOrderID=h.SalesOrderID WHERE h.OrderDate>='2024-01-01' AND h.OrderDate<'2025-01-01' AND d.OrderQty>5;
