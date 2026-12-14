/*
Purpose: Check Query Store configuration and storage state for every online user database.
Requirements: VIEW SERVER STATE / VIEW SERVER PERFORMANCE STATE and database metadata access.
Notes: Query Store is database-scoped; this script switches context per database. Read-only.
*/
SET NOCOUNT ON;
CREATE TABLE #qs
(
    database_name sysname, actual_state_desc nvarchar(60), desired_state_desc nvarchar(60),
    readonly_reason int, current_storage_mb decimal(18,2), max_storage_mb decimal(18,2),
    query_capture_mode_desc nvarchar(60), interval_length_minutes int
);
DECLARE @db sysname, @sql nvarchar(max);
DECLARE c CURSOR LOCAL FAST_FORWARD FOR
SELECT name FROM sys.databases WHERE database_id > 4 AND state_desc = N'ONLINE';
OPEN c; FETCH NEXT FROM c INTO @db;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @sql = N'USE ' + QUOTENAME(@db) + N';
    IF OBJECT_ID(N''sys.database_query_store_options'') IS NOT NULL
      INSERT #qs
      SELECT DB_NAME(), actual_state_desc, desired_state_desc, readonly_reason,
             CAST(current_storage_size_mb AS decimal(18,2)), CAST(max_storage_size_mb AS decimal(18,2)),
             query_capture_mode_desc, interval_length_minutes
      FROM sys.database_query_store_options;';
    BEGIN TRY EXEC sys.sp_executesql @sql; END TRY
    BEGIN CATCH PRINT CONCAT(N'Could not inspect ', @db, N': ', ERROR_MESSAGE()); END CATCH;
    FETCH NEXT FROM c INTO @db;
END
CLOSE c; DEALLOCATE c;
SELECT * FROM #qs ORDER BY database_name;
DROP TABLE #qs;
