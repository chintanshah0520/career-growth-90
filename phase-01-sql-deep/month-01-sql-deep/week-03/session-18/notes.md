# Session 18 (Fri 25 Dec 2026) — Index Maintenance + Query Anti-Patterns

Started Sat 26 Dec 2026. Practical results reported Sun 27 Dec 2026.

Reading: Microsoft Learn, Reorganize and rebuild indexes
https://learn.microsoft.com/en-us/sql/relational-databases/indexes/reorganize-and-rebuild-indexes?view=sql-server-ver16

## NULL logic

- Comparison with NULL gives UNKNOWN, not TRUE.
- `= NULL` never matches; use `IS NULL`.
- If a `NOT IN` list contains one NULL, the result can become zero rows with no error.
- `COUNT(column)` and `SUM(column)` skip NULL rows; `COUNT(*)` counts every row.

## Practical 1 — Five anti-pattern pairs, SQL Server Northwind

1. Function on column: `YEAR(OrderDate) = 1997` and the date-range form both scanned, same rows. 1997 is 408 of 830 orders = 49%, too many rows for a seek to help. Range form is still the correct habit because it can seek when the range is selective.
2. `SELECT *`: first query had a Key Lookup. Fixed named columns `OrderID, OrderDate, Freight` are covered by `IX_Orders_CustomerID(CustomerID) INCLUDE(OrderDate, Freight)`, so no lookup.
3. `NOT IN`: bad form 0 rows, fixed `NOT EXISTS` form 304 rows. NULL in `Employees.Region` breaks `NOT IN`.
4. Implicit conversion: no warning. `CustomerID` is `nchar(5)`, so `N'ALFKI'` matches the column type. Danger appears when the literal/column type mismatch forces conversion of the column.
5. LIKE: `'%chai%'` scanned, `'chai%'` sought. Prefix search can use the index; leading wildcard cannot. Fixed form is correct only when prefix search is the intended meaning.

## Practical 2 — Same five pairs, PostgreSQL Northwind

1. Fixed date range: Seq Scan on orders, estimated 409, actual 408, Rows Removed by Filter 422, Buffers shared hit=14, execution 0.214 ms. Same selectivity reason as SQL Server.
2. Fixed named columns: Bitmap Index Scan on `idx_orders_customer_id` + Bitmap Heap Scan, estimated 6, actual 6, Heap Blocks exact=5, execution 0.063 ms.
3. Fixed `NOT EXISTS`: Hash Anti Join, estimated 263, actual 304; Seq Scan on orders filtered `ship_region IS NOT NULL`, 323 rows, 507 removed; Hash on employees, 5 rows; execution 0.306 ms.
4. `order_id = '10248'`: Index Scan using `pk_orders`, Index Cond `(order_id = '10248'::smallint)`, actual 1 row, execution 0.056 ms. PostgreSQL cast the literal, not the column.
5. `product_name LIKE 'chai%'`: Seq Scan on products, estimated 1, actual 0, Rows Removed by Filter 77, execution 0.046 ms. PostgreSQL `LIKE` is case-sensitive and the product is `Chai`; SQL Server collation matched lowercase. Rerun `product_name LIKE 'Chai%'`: Seq Scan on products, estimated 1, actual 1, Rows Removed by Filter 76, Buffers shared hit=1, execution 0.122 ms. Correct case returns Chai; Seq Scan remains because products has only 77 rows.

## Practical 3 — Index maintenance, SQL Server Northwind

`IX_Orders_CustomerID`: fragmentation 0%, page_count 4.

Tiny index. No maintenance needed; reorganize changes nothing meaningful.

## Practical 4 — Index maintenance, PostgreSQL Northwind

Index sizes before REINDEX:

- `idx_orders_customer_id`: 48 kB
- `pk_orders`: 40 kB
- `idx_orders_order_date`: 32 kB
- `idx_orders_order_date_maint_practice`: 32 kB
- `idx_orders_ship_country_practice`: 16 kB

Index sizes after REINDEX: same sizes, no change.

Practice index was 32 kB before and after; no bloat to remove. It also duplicated existing `idx_orders_order_date` at 32 kB, so the practice copy is dropped.

## Practical 5 — Big table, AdventureWorks

`Sales.SalesOrderHeader` fragmentation:

- `PK_SalesOrderHeader_SalesOrderID`: 1.02189781021898%, 685 pages
- `AK_SalesOrderHeader_SalesOrderNumber`: 0%, 109 pages
- `AK_SalesOrderHeader_rowguid`: 0%, 102 pages
- `IX_SalesOrderHeader_CustomerID`: 0%, 55 pages
- `IX_SalesOrderHeader_SalesPersonID`: 0%, 55 pages

Decision: no reorganize or rebuild. Largest index is 685 pages with only about 1.02% fragmentation; the others are 0%. Fragmentation percent alone is not enough; page count and actual workload matter.

## Practical 6 — Big table, Bookings

Largest indexes:

- `bookings.ticket_flights.ticket_flights_pkey`: 325 MB
- `bookings.boarding_passes.boarding_passes_pkey`: 307 MB
- `bookings.boarding_passes.boarding_passes_flight_id_boarding_no_key`: 170 MB
- `bookings.boarding_passes.boarding_passes_flight_id_seat_no_key`: 170 MB
- `bookings.tickets.tickets_pkey`: 89 MB
- `bookings.bookings.bookings_pkey`: 45 MB
- `bookings.flights.flights_flight_no_scheduled_departure_key`: 6648 kB
- `bookings.flights.flights_pkey`: 4744 kB
- `bookings.seats.seats_pkey`: 48 kB
- `bookings.aircrafts_data.aircrafts_pkey`: 16 kB

Largest total table sizes:

- `boarding_passes`: 1102 MB
- `ticket_flights`: 872 MB
- `tickets`: 475 MB
- `bookings`: 151 MB
- `flights`: 32 MB
- `seats`: 144 kB
- `airports_data`: 80 kB
- `aircrafts_data`: 32 kB

Biggest index is `ticket_flights_pkey` at 325 MB. Biggest total table is `boarding_passes` at 1102 MB. Compared with the 32 kB Northwind practice index, reindexing here reads and writes hundreds of MB and needs time, disk space, and lock planning. Do not rebuild casually.

## Main lessons

- Anti-pattern fixes do not always change the plan on a tiny/selectivity-heavy table; write the correct form anyway.
- `NOT IN` with NULL is a correctness bug, not only a performance issue.
- Type mismatch matters when it forces conversion of the indexed column.
- PostgreSQL `LIKE` is case-sensitive; SQL Server behaviour depends on collation.
- Fragmentation percent without page_count is not a maintenance decision.
- REINDEX/rebuild cost scales with index size; selective maintenance beats rebuild-all.

## Shutdown note

Finished: Practicals 1-6 including PostgreSQL `Chai%` rerun, self-study Q1 and Q2 answers reviewed.
Pending: save files to GitHub and confirm Done.
Decision: no AdventureWorks or Bookings index rebuild; maintenance only when size, fragmentation, and workload justify it.
