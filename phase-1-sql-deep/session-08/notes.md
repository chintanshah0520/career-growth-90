# Session 8 — Sargable queries + joins under the hood
Date worked: Sun 20 Dec 2026

## Sargable experiment
- YEAR(OrderDate)=1997 vs date range: no plan change, 408 rows (49% of 830), scan cheapest both ways.
- June 1997 with ShipCountry: still scan — OrderDate index lacks ShipCountry, ~30 lookups cost more than 22-page scan.
- Lesson: sargable form only wins when seek + lookups beat scan (selectivity + covering).

## Joins
- SQL Server Germany join: Merge Join — inputs sorted on CustomerID.
- PostgreSQL Germany join: Hash Join, 122 rows, Execution 0.729 ms, Buffers hit=16, estimate 100 vs actual 122. 11 Germany customers hashed, orders scanned once.

## Self-study
- Q1 SQL Server: ShippedDate > DATEADD(DAY, 5, OrderDate) (> not >=).
- Q1 PostgreSQL: shipped_date > order_date + 5. Both Seq Scan, 535 rows, estimate 277.
- Two-column comparison: no single-column seek; computed column + index is real fix.
- Q2: predicted Seq Scan + Hash Join + Seq Scan both tables — engine agreed (all 830 orders needed).

## Shutdown note
- Win: predicted Hash Join shape for full join correctly.
- Gap: join prediction for filtered joins (Merge vs Hash) still building.
- Next: Session 9 Chinook window functions.
