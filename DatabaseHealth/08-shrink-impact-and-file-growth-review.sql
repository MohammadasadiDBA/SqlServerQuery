/*
Purpose: Review data/log file sizes, free space, growth settings, and log reuse wait before considering shrink.
Requirements: VIEW ANY DATABASE and file metadata visibility.
Caution: This is diagnostic only. Shrink can cause index fragmentation and repeated autogrowth.
Never shrink a log without identifying and resolving the log reuse blocker first.
*/
SELECT d.name AS database_name, d.recovery_model_desc, d.log_reuse_wait_desc,
       mf.name AS logical_file_name, mf.type_desc, mf.physical_name,
       mf.size*8.0/1024 AS allocated_mb,
       mf.max_size, mf.growth, mf.is_percent_growth
FROM sys.databases AS d
JOIN sys.master_files AS mf ON mf.database_id=d.database_id
ORDER BY d.name,mf.file_id;
