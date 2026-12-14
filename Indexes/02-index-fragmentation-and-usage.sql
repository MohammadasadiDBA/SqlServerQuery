/*
Purpose: Review index fragmentation, page count, and usage counters in the current database.
Requirements: VIEW DATABASE STATE / VIEW DATABASE PERFORMANCE STATE as applicable.
Caution: Do not rebuild/reorganize solely from a fragmentation percentage. Consider page count,
workload, edition, maintenance window, and log/AG impact. Usage counters reset after restart.
*/
SELECT
    OBJECT_SCHEMA_NAME(ips.object_id) AS schema_name,
    OBJECT_NAME(ips.object_id) AS table_name,
    i.name AS index_name, ips.index_type_desc,
    ips.avg_fragmentation_in_percent, ips.page_count,
    COALESCE(us.user_seeks,0) AS user_seeks,
    COALESCE(us.user_scans,0) AS user_scans,
    COALESCE(us.user_lookups,0) AS user_lookups,
    COALESCE(us.user_updates,0) AS user_updates
FROM sys.dm_db_index_physical_stats(DB_ID(),NULL,NULL,NULL,'LIMITED') AS ips
JOIN sys.indexes AS i ON i.object_id=ips.object_id AND i.index_id=ips.index_id
LEFT JOIN sys.dm_db_index_usage_stats AS us
  ON us.database_id=DB_ID() AND us.object_id=i.object_id AND us.index_id=i.index_id
WHERE ips.database_id=DB_ID() AND i.index_id > 0
ORDER BY ips.page_count DESC, ips.avg_fragmentation_in_percent DESC;
