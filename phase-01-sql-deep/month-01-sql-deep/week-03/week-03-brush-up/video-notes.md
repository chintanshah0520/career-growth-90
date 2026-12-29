# Session 21 — Video notes, best points only

Plan date: Mon 28 Dec 2026  
Started: Sun 27 Dec 2026

## 1. EXPLAIN vs EXPLAIN ANALYZE — PostgreSQL
Video: https://www.youtube.com/watch?v=GmX8tjT7UcQ

- EXPLAIN = map before driving. Shows planned steps, estimated cost,
  estimated rows, row width. Query does not run.
- EXPLAIN ANALYZE = drive map with stopwatch. Query really runs.
  Shows actual time, actual rows, loops, planning time, execution time.
- Best use: compare estimated rows vs actual rows at each node.
  - Close estimate: planner understood data.
  - Big mismatch: statistics, parameter value, correlation, or filter
    assumption may be wrong.
  - Wrong estimate can cause wrong join type, wrong index choice,
    bad memory grant, spill.
- Read plan inside-out / bottom-up. Deepest indented nodes produce
  rows first; parent nodes consume those rows.
- cost is planner units, not milliseconds. Do not read cost as time.
- actual time format: startup time..total time, per loop.
  - Total node time approx = total time × loops.
  - Nested Loop inner node with many loops can be main cost even when
    one loop looks small.
- Rows Removed by Filter shows work wasted reading rows then throwing away.
  - Large removed count + Seq Scan usually means filter is selective
    but no useful index/access path, or planner expects many matches.
- Seq Scan is not always bad.
  - Good when returning large share of table, small table, or index
    would cause many random heap fetches.
  - My proof: 1997 orders 408/830 = 49%, Seq Scan remained cheapest.
  - My JSONB proof: order_notes 5 rows, 2 matched, Seq Scan despite GIN.
- Index Scan is not always good.
  - Many matches can mean many heap fetches. Bitmap Index Scan +
    Bitmap Heap Scan groups heap access.
  - Index Only Scan avoids heap when all needed columns in index and
    visibility map allows; Heap Fetches shows exceptions.
- Use EXPLAIN (ANALYZE, BUFFERS) for tuning.
  - shared hit = page found in PostgreSQL shared buffers/memory.
  - shared read = page read from OS/disk cache path.
  - High buffers means query touched many pages, even if time looks
    small on warm cache.
- Planning Time vs Execution Time:
  - Planning high: complex query, many partitions/joins, planner work.
  - Execution high: data access, joins, sort, aggregation, filter work.
- Warning: EXPLAIN ANALYZE executes statement.
  - For UPDATE/DELETE/INSERT test, wrap:
    BEGIN; EXPLAIN ANALYZE ...; ROLLBACK;
  - Still takes locks and does work until rollback.
- Tuning loop:
  1. Run EXPLAIN (ANALYZE, BUFFERS).
  2. Find highest actual time × loops.
  3. Check estimated vs actual rows there.
  4. Check Rows Removed by Filter and buffers.
  5. Change one thing: query form, index, statistics/ANALYZE, data model.
  6. Run again and compare rows, buffers, time, plan shape.
- Interview line: EXPLAIN predicts, EXPLAIN ANALYZE proves; biggest
  clue is estimated rows versus actual rows at expensive node.

## 2. Blocking vs Deadlocks — SQL Server
Video: https://www.youtube.com/embed/GBJXL0E2gFU?feature=oembed

- Blocking: one transaction holds lock, another waits for same resource.
  - Temporary. Ends when holder commits or rolls back.
  - Brief blocking is normal in busy OLTP.
  - Long blocking usually means long transaction, slow query holding
    locks, missing index causing many locks, or user/app leaving
    transaction open.
- Deadlock: cycle. A holds resource 1 and waits resource 2.
  B holds resource 2 and waits resource 1.
  - Neither can finish.
  - SQL Server detects cycle, chooses victim, rolls victim back,
    error 1205. Other transaction continues.
  - Application should retry deadlock victim transaction when
    safe/idempotent.
- Same row alone is blocking, not deadlock. Deadlock needs circular wait.
- User symptom difference:
  - Blocking: query hangs/waits.
  - Deadlock: one query errors and rolls back.
- Find blocking first:
  - Head blocker = session blocking others and not blocked itself.
  - Check blocking_session_id, wait_type, wait_time, open transaction,
    last query, application/host.
  - Do not kill first. Confirm owner, business impact, rollback time.
  - Killing blocker rolls back its transaction; rollback can take time
    and locks remain during rollback.
- Reduce blocking:
  - Keep transactions short. Do not wait for user input inside transaction.
  - Read/prepare data before BEGIN when possible.
  - Update rows in consistent order across code paths.
  - Add/tune indexes so update/delete seeks few rows instead of
    scanning and locking many rows/pages.
  - Avoid SELECT * and wide updates when only few columns needed.
  - Batch very large updates/deletes to reduce lock duration,
    while keeping correctness.
  - Consider READ COMMITTED SNAPSHOT / snapshot isolation for
    reader-writer blocking, after testing tempdb/version-store cost
    and update-conflict behavior.
- Reduce deadlocks:
  - Access tables/rows in same order everywhere.
  - Keep transaction short and lock late.
  - Covering/indexed access path reduces rows/pages locked and time
    holding locks.
  - Avoid scans inside update/delete when seek possible.
  - Retry error 1205 with small backoff, limited attempts.
  - Capture deadlock graph from system_health Extended Events; read
    victim, resources, lock modes, queries, indexes involved.
- Index connection:
  - Missing index can turn one-row update into scan, touching/locking
    many rows and increasing deadlock chance.
  - Good index narrows lock footprint and shortens transaction.
  - Extra indexes still cost writes; design for real query.
- PostgreSQL contrast:
  - Writer waits for writer on same row.
  - Plain reader reads old committed version under MVCC and does not wait.
  - SQL Server Read Committed reader can wait for writer unless
    snapshot-based isolation used.
- Interview line: blocking is queue, deadlock is cycle; fix blocking by
  shortening holder, fix deadlock by consistent order, smaller lock
  footprint, and retry.

## 3. JSON / JSONB in PostgreSQL
Replacement video: https://www.youtube.com/watch?v=nxeUiRz4G-M  
Original EDB link unavailable when checked 2026-12-28:
https://www.youtube.com/watch?v=BtFes871CN0

- json stores exact input text: whitespace, key order, duplicate keys
  preserved. Queries reparse text.
- jsonb stores decomposed binary form: whitespace removed, key order
  not preserved, duplicate keys keep last value.
- Default choice: jsonb when querying/filtering/indexing.
- Use json only when exact original text/order/duplicate keys must be
  preserved, such as raw audit payload.
- Hybrid design is strongest:
  - Normal columns for stable, required, joined, filtered, sorted,
    constrained fields: id, status, customer_id, created_at, amount.
  - jsonb column for variable/sparse/changing attributes: channel
    details, optional coupon, device info, external payload extras.
  - Do not hide whole table inside jsonb. Reporting, constraints,
    joins, data quality become harder.
- Operators:
  - -> returns jsonb. Use to navigate nested object/array.
    - note->'address'->>'city'
  - ->> returns text. Use final compare/display.
    - note->>'channel' = 'web'
  - #> returns jsonb at path array.
    - note #> '{address,city}'
  - #>> returns text at path array.
    - note #>> '{address,city}'
  - @> containment: left document contains right document.
    - note @> '{"channel":"web"}'::jsonb
  - <@ contained by: reverse containment.
  - ? key exists.
    - note ? 'priority'
  - ?| any listed key exists.
    - note ?| array['coupon','priority']
  - ?& all listed keys exist.
    - note ?& array['channel','priority']
- ? , ?| , ?& check keys only, never values.
- Index choices:
  - GIN on whole jsonb supports @>, ?, ?|, ?& and jsonpath searches.
    - CREATE INDEX idx_order_notes_note_gin
      ON order_notes USING gin (note);
  - Expression B-tree for one repeated key/value filter.
    - CREATE INDEX idx_events_type
      ON events ((payload->>'type'));
    - Query must use same expression: payload->>'type' = 'refund'.
  - GIN is flexible for many keys, larger and costlier to maintain.
  - Expression index is smaller/faster for one known key, useless for
    other keys/expressions.
  - jsonb_path_ops GIN variant is smaller and faster for containment
    @>, but does not support key-existence ? operators.
- Planner still decides:
  - Small table or common value can Seq Scan even with GIN/expression index.
  - Check EXPLAIN (ANALYZE, BUFFERS), actual rows, rows removed, buffers.
- Type traps:
  - ->> returns text, so numeric compare needs cast:
    (payload->>'amount')::numeric > 100.
  - Missing key with ->> returns SQL NULL.
  - JSON null is value inside document; SQL NULL means no value.
    They are different.
  - jsonb duplicate keys: last value wins, earlier value lost.
- Building JSON from rows:
  - jsonb_build_object('channel','web','priority','high') builds object.
  - jsonb_agg(...) aggregates rows into JSON array.
  - to_jsonb(row) converts row/value to jsonb.
- Updating JSONB:
  - jsonb_set(note,'{priority}','"high"'::jsonb) returns new document;
    assign back with UPDATE.
  - note || '{"coupon":"SAVE10"}'::jsonb merges/overwrites top-level keys.
  - note - 'coupon' removes top-level key.
  - Frequent updates to many keys inside large document can rewrite
    whole value; normal columns may be better.
- Validation:
  - CHECK (jsonb_typeof(note)='object') ensures object, not array/scalar.
  - Extract important repeated keys into generated/stored columns or
    normal columns when reporting/constraint needs grow.
- My proofs:
  - order_notes channel web: ->> form and @> form both return
    10249, 10250.
  - events type refund expression index matches payload->>'type' filter.
  - Bookings contact_data email key count 1,601,080 using ? operator.
- Interview line: jsonb for flexible attributes, normal columns for
  stable queried fields; GIN for containment/key existence, expression
  B-tree for one repeated key.
