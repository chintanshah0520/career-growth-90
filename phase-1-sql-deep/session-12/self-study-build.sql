-- ===== Session 12 Self-Study =====

-- Q1: What is a deadlock? Why kill one transaction?
-- A1: Two transactions each hold what the other wants, cycle,
--     both wait forever. Database chooses victim, rolls it back,
--     other continues; otherwise blocking spreads.

-- Q2: Read Committed and Repeatable Read, solved / not solved?
-- A2: Read Committed solves dirty read (uncommitted not seen).
--     Does not solve nonrepeatable read + phantom insert.
--     Repeatable Read solves dirty + nonrepeatable.
--     Does not solve phantom in SQL Server; PostgreSQL prevents it too.
