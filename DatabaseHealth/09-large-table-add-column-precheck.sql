/*
Purpose: Pre-deployment inventory for adding a column to a large, actively used table.
Run in the target database. This script DOES NOT alter the table.
Requirements: VIEW DEFINITION and metadata visibility.
*/
DECLARE @SchemaName sysname=N'dbo', @TableName sysname=N'YourLargeTable';
SELECT
    s.name AS schema_name,t.name AS table_name,
    SUM(ps.row_count) AS approximate_row_count,
    SUM(ps.reserved_page_count)*8.0/1024 AS reserved_mb,
    SUM(ps.used_page_count)*8.0/1024 AS used_mb
FROM sys.tables AS t
JOIN sys.schemas AS s ON s.schema_id=t.schema_id
LEFT JOIN sys.dm_db_partition_stats AS ps ON ps.object_id=t.object_id
WHERE s.name=@SchemaName AND t.name=@TableName
GROUP BY s.name,t.name;
SELECT c.name,c.is_nullable,ty.name AS data_type,c.max_length,c.precision,c.scale,
       dc.definition AS default_definition
FROM sys.columns AS c
JOIN sys.types AS ty ON ty.user_type_id=c.user_type_id
LEFT JOIN sys.default_constraints AS dc
  ON dc.parent_object_id=c.object_id AND dc.parent_column_id=c.column_id
WHERE c.object_id=OBJECT_ID(QUOTENAME(@SchemaName)+N'.'+QUOTENAME(@TableName))
ORDER BY c.column_id;
-- Deployment guidance:
-- 1) Prefer adding a nullable column first, then backfill in small batches if required.
-- 2) Add constraints/defaults in a separately tested step; validate exact version/edition behavior.
-- 3) Measure lock duration, log growth, AG send/redo queues, replication/CDC effects, and rollback plan.
-- 4) Avoid one giant UPDATE on a multi-million-row table during peak traffic.
-- 5) Use a short lock timeout in deployment tooling and retry during a safe window.
