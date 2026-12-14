/*
    Title: Query Store - Top Resource Consuming Queries
    Category: Performance / Query Store
    Purpose:
      Summarizes runtime statistics stored by Query Store for a selected
      time window. Useful for comparing query workload beyond the plan cache.

    Requirements:
      SQL Server 2016+.
      Run in the target database.
      Query Store must be enabled and contain runtime statistics.

    Cautions:
      - Query Store interval aggregation and capture policy affect the results.
      - Runtime values are aggregated across intervals and plans.
      - This query reports total CPU and duration; change ORDER BY to investigate
        logical reads or execution count.
*/

SET NOCOUNT ON;

DECLARE @FromDate datetimeoffset = DATEADD(DAY, -7, SYSDATETIMEOFFSET());
DECLARE @ToDate   datetimeoffset = SYSDATETIMEOFFSET();

IF NOT EXISTS
(
    SELECT 1
    FROM sys.database_query_store_options
    WHERE actual_state_desc <> 'OFF'
)
BEGIN
    THROW 50001, 'Query Store is OFF for the current database.', 1;
END;

SELECT TOP (100)
    q.query_id,
    p.plan_id,
    SUM(rs.count_executions) AS execution_count,
    SUM(rs.avg_cpu_time * rs.count_executions) / 1000.0 AS total_cpu_ms,
    SUM(rs.avg_duration * rs.count_executions) / 1000.0 AS total_duration_ms,
    SUM(rs.avg_logical_io_reads * rs.count_executions) AS estimated_logical_reads,
    MAX(rs.last_execution_time) AS last_execution_time,
    qt.query_sql_text
FROM sys.query_store_query AS q
INNER JOIN sys.query_store_query_text AS qt
    ON qt.query_text_id = q.query_text_id
INNER JOIN sys.query_store_plan AS p
    ON p.query_id = q.query_id
INNER JOIN sys.query_store_runtime_stats AS rs
    ON rs.plan_id = p.plan_id
INNER JOIN sys.query_store_runtime_stats_interval AS rsi
    ON rsi.runtime_stats_interval_id = rs.runtime_stats_interval_id
WHERE
    rsi.start_time < @ToDate
    AND rsi.end_time > @FromDate
    AND rs.execution_type = 0
GROUP BY
    q.query_id,
    p.plan_id,
    qt.query_sql_text
ORDER BY
    total_cpu_ms DESC;
