# When a fast query suddenly goes slow

First 5 checks, in order (SQL Server; PostgreSQL equivalents in brackets):

1. **Check the plan** — actual execution plan (Ctrl+M [EXPLAIN ANALYZE]): seek or scan, estimated vs actual rows, which operator has the highest cost. The plan points at which check below to chase.
2. **Check data change** — were records inserted, updated or deleted? Did volume or distribution change? Code unchanged + data changed = different plan, slower query.
3. **Check statistics** — are they up to date? Estimated rows far from actual rows means stale statistics. Refresh: `UPDATE STATISTICS` [PostgreSQL: `ANALYZE`]. Remember plan cache: `OPTION (RECOMPILE)` to see the new estimate.
4. **Check indexes** — was an index dropped, added or changed? Duplicate index created? Do index keys and INCLUDE columns still match the query?
5. **Check table structure change** — columns or types changed?

Proven in Session 5: Germany estimate stayed 122 vs actual 199 after a 77-row bulk update (stale statistics), exact 199 after refresh; duplicate index cost 5,000+ logical reads vs 20 on writes.
