/*
Purpose: Inspect TempDB file allocation and session/task space consumption.
Requirements: VIEW SERVER STATE / VIEW SERVER PERFORMANCE STATE depending on version.
Caution: Snapshot is point-in-time; internal allocations can change rapidly.
*/
SELECT
    name, type_desc, physical_name,
    size * 8.0 / 1024 AS size_mb,
    CASE WHEN max_size = -1 THEN NULL ELSE max_size * 8.0 / 1024 END AS max_size_mb,
    growth, is_percent_growth
FROM tempdb.sys.database_files
ORDER BY file_id;
SELECT
    SUM(user_object_reserved_page_count) * 8.0 / 1024 AS user_objects_mb,
    SUM(internal_object_reserved_page_count) * 8.0 / 1024 AS internal_objects_mb,
    SUM(version_store_reserved_page_count) * 8.0 / 1024 AS version_store_mb,
    SUM(unallocated_extent_page_count) * 8.0 / 1024 AS free_space_mb
FROM tempdb.sys.dm_db_file_space_usage;
SELECT TOP (30)
    s.session_id, s.login_name, s.host_name, s.program_name,
    (u.user_objects_alloc_page_count-u.user_objects_dealloc_page_count)*8.0/1024 AS user_objects_mb,
    (u.internal_objects_alloc_page_count-u.internal_objects_dealloc_page_count)*8.0/1024 AS internal_objects_mb
FROM sys.dm_db_session_space_usage AS u
JOIN sys.dm_exec_sessions AS s ON s.session_id=u.session_id
ORDER BY user_objects_mb + internal_objects_mb DESC;
