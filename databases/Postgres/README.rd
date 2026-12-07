# Postgres sample databases

Sample databases for PostgreSQL, used in the career-growth-90 plan.
Each project below lists where it was downloaded from and how to load it.

## Northwind — Northwind/northwind-postgres.sql
- Source: https://github.com/pthom/northwind_psql — the file northwind.sql from that repo.
- What it is: trading company data — customers, orders, order details, products, suppliers, employees. 830 orders. This is the main dataset of the plan, the same data as the SQL Server Northwind.
- Load in Neon: sign in at console.neon.tech → open project career-growth → open database northwind → open the SQL Editor → paste the whole content of Northwind/northwind-postgres.sql → Run → then run SELECT COUNT(*) FROM orders; and check you get 830.
- Load in pgAdmin: create a database named northwind → right-click it → Query Tool → open Northwind/northwind-postgres.sql → Run (F5) → then run SELECT COUNT(*) FROM orders; and check you get 830.

## Chinook — Chinook/chinook-postgres.sql
- Source: https://github.com/lerocha/chinook-database — the file Chinook_PostgreSql.sql, in the folder ChinookDatabase/DataSources in that repo.
- What it is: digital music store — artists, albums, tracks, playlists, customers, invoices. The same data as the SQL Server Chinook in databases/SQLServer/Chinook.
- Load in pgAdmin: create a database named chinook → right-click it → Query Tool → open Chinook/chinook-postgres.sql → Run (F5) → then run a count on any table, for example SELECT COUNT(*) FROM "Artist"; and check it returns a number with no error.

## Pagila — Pagila/pagila-schema.sql and Pagila/pagila-data.sql
- Source: https://github.com/devrimgunduz/pagila
- What it is: DVD rental store — films, actors, customers, rentals, payments. Postgres only, there is no SQL Server version.
- Load in pgAdmin, in this order: create a database named pagila → right-click it → Query Tool → open Pagila/pagila-schema.sql → Run (F5) → then open Pagila/pagila-data.sql → Run (F5). The schema file must run first, the data file second. Then run SELECT COUNT(*) FROM film; and check it returns a number with no error.

## AdventureWorks — the files in the AdventureWorks folder
- Source: https://github.com/lorint/AdventureWorks-for-Postgres
- What it is: the Postgres port of Microsoft's AdventureWorks — 68 tables, HR, sales and production. The same data as the SQL Server AdventureWorks in databases/SQLServer/AdventureWorks, but a different setup.
- Load with psql, because its install.sql reads the CSV files in the same folder: open PowerShell → go into this Postgres AdventureWorks folder → run: psql -d adventureworks -f install.sql (create the empty database adventureworks in pgAdmin first). Keep all the files together in this folder; install.sql will fail if the CSV files are moved away from it.

## Bookings — Bookings/bookings-postgres.sql
- Source: https://edu.postgrespro.com/demo-big-en.zip — the .sql file inside that zip, from Postgres Pro.
- What it is: airline bookings — flights, bookings, tickets, boarding passes. Postgres only. Large data, used for indexing and execution-plan practice where Northwind is too small.
- Load with psql, because the file is too large for most editors: create a database named bookings in pgAdmin → open PowerShell in the Bookings folder → run: psql -d bookings -f bookings-postgres.sql → then run SELECT COUNT(*) FROM flights; and check it returns a number with no error.
