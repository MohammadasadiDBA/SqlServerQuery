/*
    Title: Database File Size and Autogrowth Inventory
    Category: Database Health / Capacity
    Purpose:
      Lists data and log file allocated size, growth setting, maximum size,
      and physical path across databases.

    Requirements:
      SQL Server 2016+; VIEW ANY DATABASE and metadata visibility.
      Some file metadata can require additional permissions.

    Notes:
      - This is allocated file size, not actual used space.
      - FILEPROPERTY(name, 'SpaceUsed') is database-context dependent and must
        not be used from master to estimate space used in every database.
      - Log-file used space is not calculated here; use DBCC SQLPERF(LOGSPACE)
        or sys.dm_db_log_space_usage in each database for log utilization.
      - Growth values are either MB or percent depending on is_percent_growth.
      - Review growth settings against file size, storage latency, and workload.
*/

SET NOCOUNT ON;

SELECT
    d.name AS database_name,
    d.state_desc,
    d.recovery_model_desc,
    mf.file_id,
    mf.name AS logical_file_name,
    mf.type_desc,
    mf.physical_name,
    CAST(mf.size * 8.0 / 1024 AS decimal(18,2)) AS allocated_size_mb,
    CASE
        WHEN mf.is_percent_growth = 1
        THEN CONCAT(mf.growth, '%')
        ELSE CONCAT(CAST(mf.growth * 8.0 / 1024 AS decimal(18,2)), ' MB')
    END AS autogrowth_setting,
    CASE
        WHEN mf.max_size = -1 THEN 'UNLIMITED'
        ELSE CONCAT(CAST(mf.max_size * 8.0 / 1024 AS decimal(18,2)), ' MB')
    END AS max_size
FROM sys.master_files AS mf
INNER JOIN sys.databases AS d
    ON d.database_id = mf.database_id
ORDER BY
    d.name,
    mf.type,
    mf.file_id;
