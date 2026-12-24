-- R1 Window running total (corrected ASC)
SELECT CustomerID, OrderID, OrderDate, Freight,
       SUM(Freight) OVER (PARTITION BY CustomerID
                          ORDER BY OrderDate, OrderID
                          ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_freight
FROM Orders
ORDER BY CustomerID, OrderDate, OrderID;

-- R2 CTE above average country freight (correct as written)
WITH total_freight AS (
    SELECT ShipCountry, SUM(Freight) AS tot_freight
    FROM Orders
    GROUP BY ShipCountry
)
SELECT ShipCountry, tot_freight
FROM total_freight
WHERE tot_freight > (SELECT AVG(tot_freight) FROM total_freight);

-- P1 PG rank in category (correct)
SELECT product_name, category_id, unit_price,
       RANK() OVER (PARTITION BY category_id ORDER BY unit_price DESC) AS rn
FROM products
ORDER BY category_id, rn;

-- P3 index design
CREATE INDEX IX_Orders_CustomerID_OrderDate
ON dbo.Orders (CustomerID, OrderDate);
-- Existing IX_Orders_CustomerID (CustomerID) INCLUDE (OrderDate, Freight):
-- seek + no lookup, Sort stays because INCLUDE not ordered.

-- P5 PG freight per country (corrected DESC)
SELECT ship_country, SUM(freight) AS total
FROM orders
GROUP BY ship_country
HAVING SUM(freight) > 1000
ORDER BY total DESC;
-- Plan seen: Seq Scan 830 -> HashAggregate filter removed 7 -> Sort, 14 rows,
-- Buffers hit 14, execution 0.453ms.
