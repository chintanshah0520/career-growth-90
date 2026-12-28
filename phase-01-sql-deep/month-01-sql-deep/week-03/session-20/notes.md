# Session 20 — PostgreSQL JSONB + Project 2 in Postgres
Date: Sun 27 Dec 2026

## Olist PostgreSQL load
Database Olist, all 9 tables:
category_translation 71, customers 99,441, geolocation 1,000,163,
order_items 112,650, order_payments 103,886, order_reviews 99,224,
orders 99,441, products 32,951, sellers 3,095.
Reviews first failed WIN1252 to UTF8; fixed PGCLIENTENCODING=UTF8 and ENCODING 'UTF8'.
SQL Server translation count 72 likely includes header row; correct data rows 71.

## JSONB drill
order_notes(order_id int, note jsonb), GIN index idx_order_notes_note_gin.
-> returns JSON, ->> returns text, @> containment, ? key exists.
Web containment plan Seq Scan, 2 rows, 3 removed, execution 0.041 ms.
Tiny table, planner did not use GIN index.

## Bookings JSONB
tickets.contact_data email/phone extracted with ->>.
airports_data airport_name/city English extracted with ->>'en'.
Tickets with email key: 1,601,080.

## Reports
Report 1 Jan-Mar 1997 counts 33, 29, 30.
Report 2 top QUICK 28 orders about 110,277.30; ERNSH second; SAVEA third.

## T-SQL vs PostgreSQL differences
TOP (10) vs LIMIT 10.
YEAR/MONTH vs EXTRACT(YEAR/MONTH FROM date).
Joined names CustomerID/OrderDate vs underscore customer_id/order_date.
[Order Details] vs order_details.
dbo. schema vs public schema default.
SQL Server BIT 0/1 vs PostgreSQL BOOLEAN true/false.

## Shutdown note
Finished: Olist PostgreSQL load, JSONB drill, Bookings JSONB, Reports 1-2, Q1/Q2.
Pending: SQL Server translation header check, save/commit/push.
Decision: JSONB for flexible sparse attributes, normal columns/table for fixed frequent data.
