# Bookings (Postgres)

bookings-postgres.sql is 887.94 MB, which is over GitHub's 100 MB per-file limit, so the SQL file is not stored in this repo.

Local copy on the laptop: Downloads\plan-data\bookings\bookings-postgres.sql

Source: Postgres Pro demo database, https://edu.postgrespro.com/demo-big-en.zip - the file demo-big-en.sql from that zip, renamed to bookings-postgres.sql.

Load it: create an empty database named bookings, then from the folder that holds bookings-postgres.sql run: psql -d bookings -f bookings-postgres.sql
