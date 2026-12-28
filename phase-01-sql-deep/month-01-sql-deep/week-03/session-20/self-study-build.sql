-- Q1: order_id and channel where note contains priority key
SELECT order_id, note->>'channel' AS channel
FROM order_notes
WHERE note ? 'priority';
-- Result: 10248 phone, 10249 web, 10250 web, 10252 phone

-- Q2: When JSONB good, when hiding table?
-- JSONB good for flexible, changing, sparse/rare attributes where keys differ by row.
-- Space saving is not main reason; JSONB can use more space.
-- Hiding a table when same keys appear in most rows and are filtered, joined,
-- sorted, constrained, or reported often; use normal columns/table then.
