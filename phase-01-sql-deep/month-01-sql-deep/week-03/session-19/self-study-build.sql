-- Session 19 self-study
-- Question: Report 3 employee order count and percentage of all orders.
-- Output employee ID, full name, order count, percentage 2 decimals.
-- Sort order_count DESC, employee ID ASC.

-- Answer SQL Server, database Northwind
USE Northwind;
GO
WITH emp AS (
Select e.EmployeeID, CONCAT(e.LastName, ', ', e.FirstName) as FullName, COUNT(o.OrderID) as order_count
FROM Employees e 
JOIN Orders o on e.EmployeeID = o.EmployeeID
GROUP BY e.EmployeeID, CONCAT(e.LastName, ', ', e.FirstName)
),
total_cnt AS (
SELECT SUM(order_count) as Total_count
FROM emp
)
Select *, CAST((CAST(order_count AS DECIMAL(5, 2))  * 100) / (SELECT Total_count from total_cnt) AS DECIMAL(5, 2)) AS percentage_orders
FROM emp
ORDER BY order_count desc, EmployeeID;
GO

-- Top 3 SQL Server
-- 4 Peacock, Margaret 156 18.80
-- 3 Leverling, Janet 127 15.30
-- 1 Davolio, Nancy 123 14.82

-- Answer PostgreSQL, database Northwind
WITH emp AS (
Select e.employee_id, CONCAT(e.last_name, ', ', e.first_name) as FullName, COUNT(o.order_id) as order_count
FROM employees e 
JOIN orders o on e.employee_id = o.employee_id
GROUP BY e.employee_id, CONCAT(e.last_name, ', ', e.first_name)
),
total_cnt AS (
SELECT SUM(order_count) as Total_count
FROM emp
)
Select *, CAST((CAST(order_count AS DECIMAL(5, 2))  * 100) / (SELECT Total_count from total_cnt) AS DECIMAL(5, 2)) AS percentage_orders
FROM emp
ORDER BY order_count desc, employee_id;

-- Top 3 PostgreSQL
-- 4 Peacock, Margaret 156 18.80
-- 3 Leverling, Janet 127 15.30
-- 1 Davolio, Nancy 123 14.82
