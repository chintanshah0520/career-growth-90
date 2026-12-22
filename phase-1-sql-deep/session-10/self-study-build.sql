WITH total_product AS (SELECT ProductID, SUM(Quantity) AS Total FROM [Order Details] GROUP BY ProductID),
Average_product AS (SELECT ProductID, Total FROM total_product WHERE Total > (SELECT AVG(Total) FROM total_product))
SELECT ProductID, Total FROM Average_product;

WITH total_product AS (SELECT product_id, SUM(quantity) AS total FROM order_details GROUP BY product_id),
average_product AS (SELECT product_id, total FROM total_product WHERE total > (SELECT AVG(total) FROM total_product))
SELECT product_id, total FROM average_product;
-- Q2: prettier for complex joins/windows; plan change recursive/reused/MATERIALIZED

-- Extra test 1: 1997 count above own average yearly count
WITH total_freight AS (SELECT CustomerID, DATEPART(YEAR, OrderDate) AS yr, COUNT(OrderID) AS order_count, SUM(Freight) AS total FROM Orders GROUP BY CustomerID, DATEPART(YEAR, OrderDate)),
Average_Order AS (SELECT CustomerID, AVG(order_count * 1.0) AS Average_order FROM total_freight GROUP BY CustomerID)
SELECT tf.CustomerID, order_count, Average_order, total FROM total_freight tf JOIN Average_Order ao ON tf.CustomerID = ao.CustomerID WHERE yr = 1997 AND order_count > Average_order;

-- Extra test 2: best year per product, quantity > 500, RANK keeps ties
WITH total_quantity AS (SELECT od.ProductID, DATEPART(YEAR, o.OrderDate) AS yr, SUM(od.Quantity) AS total_qt FROM [Order Details] od JOIN Orders o ON od.OrderID = o.OrderID GROUP BY od.ProductID, DATEPART(YEAR, o.OrderDate)),
Highest_quantity AS (SELECT ProductID, yr, total_qt, RANK() OVER (PARTITION BY ProductID ORDER BY total_qt DESC) AS rn FROM total_quantity)
SELECT ProductID, yr, total_qt FROM Highest_quantity WHERE total_qt > 500 AND rn = 1;
