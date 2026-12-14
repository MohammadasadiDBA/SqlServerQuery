/*
Purpose: Report allocated and used space by table/index in the current database.
Requirements: VIEW DATABASE STATE or appropriate metadata visibility; execute in target database.
*/
SELECT
    s.name AS schema_name, t.name AS table_name,
    SUM(ps.row_count) AS row_count,
    CAST(SUM(ps.reserved_page_count) * 8.0 / 1024 AS decimal(18,2)) AS reserved_mb,
    CAST(SUM(ps.used_page_count) * 8.0 / 1024 AS decimal(18,2)) AS used_mb,
    CAST(SUM(ps.in_row_data_page_count + ps.lob_used_page_count + ps.row_overflow_used_page_count)
         * 8.0 / 1024 AS decimal(18,2)) AS data_mb
FROM sys.dm_db_partition_stats AS ps
JOIN sys.tables AS t ON t.object_id = ps.object_id
JOIN sys.schemas AS s ON s.schema_id = t.schema_id
GROUP BY s.name, t.name
ORDER BY reserved_mb DESC;
-- Index-level detail
SELECT OBJECT_SCHEMA_NAME(ps.object_id) AS schema_name,
       OBJECT_NAME(ps.object_id) AS table_name, i.name AS index_name,
       i.type_desc, ps.row_count,
       CAST(ps.reserved_page_count * 8.0 / 1024 AS decimal(18,2)) AS reserved_mb,
       CAST(ps.used_page_count * 8.0 / 1024 AS decimal(18,2)) AS used_mb
FROM sys.dm_db_partition_stats AS ps
JOIN sys.indexes AS i ON i.object_id=ps.object_id AND i.index_id=ps.index_id
ORDER BY reserved_mb DESC;
