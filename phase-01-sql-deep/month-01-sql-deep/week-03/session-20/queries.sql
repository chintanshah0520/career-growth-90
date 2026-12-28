-- Olist PostgreSQL count check
SELECT 'customers' table_name, COUNT(*) rows_count FROM olist_customers_dataset
UNION ALL SELECT 'geolocation', COUNT(*) FROM olist_geolocation_dataset
UNION ALL SELECT 'order_items', COUNT(*) FROM olist_order_items_dataset
UNION ALL SELECT 'order_payments', COUNT(*) FROM olist_order_payments_dataset
UNION ALL SELECT 'order_reviews', COUNT(*) FROM olist_order_reviews_dataset
UNION ALL SELECT 'orders', COUNT(*) FROM olist_orders_dataset
UNION ALL SELECT 'products', COUNT(*) FROM olist_products_dataset
UNION ALL SELECT 'sellers', COUNT(*) FROM olist_sellers_dataset
UNION ALL SELECT 'category_translation', COUNT(*) FROM product_category_name_translation
ORDER BY table_name;

-- JSONB drill, PostgreSQL Northwind
DROP TABLE IF EXISTS order_notes;
CREATE TABLE order_notes (order_id int, note jsonb);
INSERT INTO order_notes VALUES
(10248,'{"channel":"phone","priority":"high"}'),
(10249,'{"channel":"web","priority":"low"}'),
(10250,'{"channel":"web","priority":"high","coupon":"SAVE10"}'),
(10251,'{"channel":"store"}'),
(10252,'{"channel":"phone","priority":"medium"}');
SELECT order_id, note->>'channel' AS channel, note->>'priority' AS priority
FROM order_notes WHERE note->>'priority'='high';
SELECT order_id, note FROM order_notes WHERE note @> '{"channel":"web"}';
CREATE INDEX idx_order_notes_note_gin ON order_notes USING GIN(note);
EXPLAIN ANALYZE SELECT order_id, note FROM order_notes WHERE note @> '{"channel":"web"}';

-- Bookings JSONB, database Bookings
SELECT ticket_no, passenger_name, contact_data->>'email' AS email,
       contact_data->>'phone' AS phone
FROM bookings.tickets LIMIT 10;
SELECT airport_code, airport_name->>'en' AS airport_name_en, city->>'en' AS city_en
FROM bookings.airports_data ORDER BY airport_code LIMIT 10;
SELECT COUNT(*) AS with_email FROM bookings.tickets WHERE contact_data ? 'email';

-- Report 1 PostgreSQL
SELECT EXTRACT(YEAR FROM o.order_date)::int AS order_year,
       EXTRACT(MONTH FROM o.order_date)::int AS order_month,
       COUNT(DISTINCT o.order_id) AS order_count,
       SUM(od.unit_price*od.quantity*(1-od.discount)) AS total_value
FROM orders o JOIN order_details od ON od.order_id=o.order_id
WHERE o.order_date>='1997-01-01' AND o.order_date<'1998-01-01'
GROUP BY EXTRACT(YEAR FROM o.order_date), EXTRACT(MONTH FROM o.order_date)
ORDER BY order_year, order_month;

-- Report 2 PostgreSQL
WITH customer_totals AS (
 SELECT c.customer_id,c.company_name,COUNT(DISTINCT o.order_id) AS order_count,
        SUM(od.unit_price*od.quantity*(1-od.discount)) AS total_value
 FROM customers c JOIN orders o ON o.customer_id=c.customer_id
 JOIN order_details od ON od.order_id=o.order_id
 GROUP BY c.customer_id,c.company_name
), ranked AS (
 SELECT customer_id,company_name,order_count,total_value,
        RANK() OVER (ORDER BY total_value DESC) AS value_rank
 FROM customer_totals
)
SELECT value_rank,customer_id,company_name,order_count,total_value
FROM ranked ORDER BY total_value DESC,customer_id LIMIT 10;
