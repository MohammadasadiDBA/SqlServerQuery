/*
    Title: Transaction Log Space Usage
    Category: Database Health / Capacity
    Purpose:
      Reports allocated transaction-log size and percentage currently in use
      for databases on the instance.

    Requirements:
      SQL Server 2016+.
      DBCC SQLPERF('LOGSPACE') access.

    Notes:
      - A high used percentage is a symptom, not a root cause.
      - Check log_reuse_wait_desc in sys.databases to investigate why log space
        cannot be reused.
      - Consider active transactions, log backups, AG send queues, replication,
        and recovery model before taking action.
*/

SET NOCOUNT ON;

CREATE TABLE #LogSpace
(
    DatabaseName sysname,
    LogSizeMB float,
    LogSpaceUsedPercent float,
    Status int
);

INSERT INTO #LogSpace
EXEC ('DBCC SQLPERF (LOGSPACE)');

SELECT
    ls.DatabaseName,
    d.state_desc,
    d.recovery_model_desc,
    CAST(ls.LogSizeMB AS decimal(18,2)) AS log_size_mb,
    CAST(ls.LogSpaceUsedPercent AS decimal(6,2)) AS log_used_percent,
    CAST(ls.LogSizeMB * ls.LogSpaceUsedPercent / 100.0 AS decimal(18,2)) AS log_used_mb,
    d.log_reuse_wait_desc
FROM #LogSpace AS ls
LEFT JOIN sys.databases AS d
    ON d.name = ls.DatabaseName
ORDER BY
    ls.LogSpaceUsedPercent DESC;

DROP TABLE #LogSpace;
