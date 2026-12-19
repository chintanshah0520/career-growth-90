# Project 1 — Before: slow orders report

Engine: SQL Server, database Northwind (SSMS, actual plan Ctrl+M)
Date: Fri 18 Dec 2026

## Report query
SELECT o.OrderDate, o.Freight, o.ShipName, c.ContactName, od.Quantity
FROM Orders o
JOIN Customers c ON o.CustomerID = c.CustomerID
JOIN [Order Details] od ON o.OrderID = od.OrderID
WHERE o.RequiredDate > '1996-07-08'
ORDER BY o.OrderDate;

## Before result
- Rows returned: 2,155
- Logical reads: Customers 5, Orders 22, Order Details 11 (total 38)
- Plan: Clustered Index Scan on all three tables, 2 Hash Match joins, Sort at the end
- Highest-cost operator: Hash Match inner join with Order Details

## Why it is slow (analysis)
- `RequiredDate > '1996-07-08'` keeps almost all orders (Northwind orders start July 1996), so the report returns nearly every order detail row. RequiredDate has no index.
- When a query needs almost every row, scanning is actually the cheapest plan — an index cannot help much.
- Hash Match joins do not preserve order, so the ORDER BY OrderDate needs a Sort on the full joined result.
