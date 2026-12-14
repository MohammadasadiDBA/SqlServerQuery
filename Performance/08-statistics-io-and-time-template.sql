/*
Purpose: Template to measure one statement's logical reads, CPU, and elapsed time.
Run in a test session and compare actual execution plans before/after a change.
*/
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
-- Paste the target SELECT / DML statement below:
-- SELECT ...
SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;
-- Logical reads are pages read from the buffer cache; physical reads require storage I/O.
-- Compare the same parameters, data volume, cache conditions, and concurrency.
