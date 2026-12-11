-- Session 2 self-study
-- Q1: design ONE index for the report:
--     ProductName and UnitPrice for Category 1, sorted by UnitPrice DESC.
-- Table: Products(ProductID, ProductName, CategoryID, UnitPrice, UnitsInStock)
-- Existing indexes: clustered PK_Products on ProductID;
--   nonclustered on CategoryID, on ProductName, on SupplierID.
-- PostgreSQL: products(product_id, product_name, category_id, unit_price,
--   units_in_stock), index products_pkey on product_id.

-- ============================================================
-- Q1(a) SQL Server: the report, before plan (Ctrl+M)
-- Result: Clustered Index Scan.
-- Why not the CategoryID index? It holds only CategoryID + ProductID;
-- the report also needs ProductName and UnitPrice, so using it means a
-- Key Lookup per row. Products has 77 rows — scanning is cheaper.
-- (First attempt missed the ORDER BY; added below.)
-- ============================================================
SELECT ProductName, UnitPrice
FROM Products
WHERE CategoryID = 1
ORDER BY UnitPrice DESC;

-- ============================================================
-- Q1(b/c) Designs tried, in order
-- ============================================================

-- Design 1 (rejected in thinking): index on UnitPrice only.
-- Does not serve the CategoryID filter; CategoryID and ProductName are
-- missing, so the engine would need Key Lookups to check the category
-- and fetch the name.

-- Design 2: (UnitPrice, CategoryID) INCLUDE (ProductName)
-- Prediction: Sort gone, Index Seek used.
-- Actual: Index SCAN, no Sort operator, logical reads 2.
-- Sort gone because the index is in price order; but Category 1 rows are
-- scattered through it (UnitPrice first), so there is no Category 1
-- section to seek to — the whole index is walked and filtered.
-- No Key Lookups: ProductName rides along in INCLUDE.
CREATE INDEX IX_Products_UnitPrice_CategoryID
ON Products(UnitPrice, CategoryID)
INCLUDE (ProductName);

SET STATISTICS IO ON;
SELECT ProductName, UnitPrice
FROM Products
WHERE CategoryID = 1
ORDER BY UnitPrice DESC;
SET STATISTICS IO OFF;
-- Plan: Index Scan, no Sort. Table 'Products': scan count 1, logical reads 2.

DROP INDEX IX_Products_UnitPrice_CategoryID ON Products;

-- Design 3 (final): (CategoryID, UnitPrice) INCLUDE (ProductName)
-- Actual: Index SEEK, no Sort.
-- The index is sorted by CategoryID first and by UnitPrice within each
-- category, so the engine seeks to the Category 1 section and reads it
-- in order (backwards for DESC). Rows come out already sorted,
-- and only the matching section of the index is read.
CREATE INDEX IX_Products_CategoryID_UnitPrice
ON Products(CategoryID, UnitPrice)
INCLUDE (ProductName);

SET STATISTICS IO ON;
SELECT ProductName, UnitPrice
FROM Products
WHERE CategoryID = 1
ORDER BY UnitPrice DESC;
SET STATISTICS IO OFF;
-- Plan: Index Seek, no Sort.

-- Q1(d): Did the sort disappear, why?
-- Yes. The index delivers the Category 1 rows already in UnitPrice order,
-- so no separate Sort operator is needed. Same columns, different order,
-- different plan: (UnitPrice, CategoryID) = Index Scan;
-- (CategoryID, UnitPrice) = Index Seek. Column order is the design.
-- Seek reads only the matching section; scan reads the whole index.
-- Seek wins when the filter is selective; when most rows match
-- (e.g. 1997 = 49% of orders), a scan can be cheaper and the planner
-- chooses it even when a seek is possible.

-- ============================================================
-- Q1 in PostgreSQL: same report, same design, different names
-- No clustered index in PostgreSQL (table is a heap);
-- plan words are Seq Scan / Index Scan.
-- ============================================================

-- Before
EXPLAIN ANALYZE
SELECT product_name, unit_price
FROM products
WHERE category_id = 1
ORDER BY unit_price DESC;

-- Check existing indexes
SELECT indexname, indexdef FROM pg_indexes WHERE tablename = 'products';

-- The designed index, PostgreSQL form (INCLUDE works the same)
CREATE INDEX idx_products_category_price
ON products (category_id, unit_price)
INCLUDE (product_name);

-- After: predict Index Scan on idx_products_category_price, no Sort
EXPLAIN ANALYZE
SELECT product_name, unit_price
FROM products
WHERE category_id = 1
ORDER BY unit_price DESC;

-- ============================================================
-- Q2 (no code): "Index every column of Products and every query
-- will be fast" — why that is wrong (3 lines)
-- ============================================================
-- Not every column is filtered or sorted on its own; indexes should match
-- the column combinations applications actually use (filter + sort + display).
-- Each extra index adds write cost: every INSERT/UPDATE/DELETE must
-- maintain it, plus the storage it takes — index everything and one row
-- insert becomes writing the row plus updating every index.
-- Duplicate or overlapping indexes pay that maintenance cost twice
-- for the same benefit.
