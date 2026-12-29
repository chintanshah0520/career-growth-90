# Session 21 — Weekly brush-up 3

Plan date: Mon 28 Dec 2026  
Started: Sun 27 Dec 2026  
Continued: Mon 28 Dec 2026 evening

## Done
- R1 anti-pattern rewrites, SQL Server and PostgreSQL.
- R2 parameter sniffing words answer, corrected.
- R3 JSONB refund query and expression index.
- Timed 1 total freight per ShipCountry, SQL Server.
- Timed 2 ROW_NUMBER per customer, PostgreSQL.
- Timed 3 covering index INCLUDE explanation.
- Timed 4 PostgreSQL writer waits, reader reads old committed value.
- Timed 5 JSONB channel web, plus @>, ?|, ?& difference.
- Week 3 cheat-sheet section created.
- Video best points created for cheat sheet and video-notes file.
- Original third JSONB video link unavailable. Replacement used:
  https://www.youtube.com/watch?v=nxeUiRz4G-M

## Corrections to remember
- Use ISO dates: '1996-01-01', not '01-01-1996'.
- LIKE '%chai%' contains cannot normal B-tree seek.
  LIKE 'Chai%' starts-with can seek, but meaning changes.
- PostgreSQL LIKE is case-sensitive. Chai needs capital C.
- Parameter sniffing: cached plan, not cached memory.
  Check parameter values, estimated vs actual rows, RECOMPILE proof.
- events table was practice-created, not loaded dataset.
- Timed 3 question needs exact query before deciding lookup.
- ?| and ?& check keys exist only, never values.
- @> checks containment, including key and value.

## Export / save check
- redo.sql contains R1-R3 and Timed 1-5.
- notes.md contains session summary and shutdown note.
- video-notes.md contains best points from all 3 videos.
- cheat-sheets/sqlserver-vs-postgres.md needs Week 3 section appended.
  Do not replace Week 1/2 content.
- SQL Server Olist product_category_name_translation still needs
  header-row check: SQL Server count 72, PostgreSQL count 71.
  Check product_category_name = 'product_category_name', delete if present.

## Stuck list
- No current stuck query.
- Watch replacement JSONB video if not watched fully.
- Confirm repo folder migration/commit state before assuming folders moved.

## Shutdown note
1 win: Timed mix completed, including JSONB @> versus ?| difference.
1 gap: question details must state engine, database, table status, exact query.
Next first task: Session 22.
