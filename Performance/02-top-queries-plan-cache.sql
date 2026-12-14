/*
    Title: Top Cached Queries by Resource Consumption
    Category: Performance / Query Tuning
    Purpose:
      Ranks statements currently represented in the plan cache by total
      worker time, elapsed time, logical reads and execution count.

    Requirements:
      SQL Server 2016+ and server-state DMV permissions.

    Important interpretation:
      - Values are aggregates since the plan entered the cache, not lifetime totals.
      - Plan cache is volatile and can be cleared by restart, memory pressure,
        recompile, or explicit cache-clearing commands.
      - High total cost identifies workload impact; high average cost identifies
        expensive individual executions. Investigate both.
      - Query Store is preferable for durable historical analysis.
*/

SET NOCOUNT ON;

DECLARE @TopN int = 100;

;WITH QueryStats AS
(
    SELECT TOP (@TopN)
        qs.query_hash,
        qs.query_plan_hash,
        qs.sql_handle,
        qs.plan_handle,
        qs.statement_start_offset,
        qs.statement_end_offset,
        qs.execution_count,
        qs.total_worker_time,
        qs.total_elapsed_time,
        qs.total_logical_reads,
        qs.total_logical_writes,
        qs.creation_time,
        qs.last_execution_time
    FROM sys.dm_exec_query_stats AS qs
    ORDER BY
        qs.total_worker_time DESC
)
SELECT
    qs.query_hash,
    qs.query_plan_hash,
    qs.execution_count,
    qs.total_worker_time / 1000.0 AS total_cpu_ms,
    (qs.total_worker_time / NULLIF(qs.execution_count, 0)) / 1000.0 AS avg_cpu_ms,
    qs.total_elapsed_time / 1000.0 AS total_elapsed_ms,
    (qs.total_elapsed_time / NULLIF(qs.execution_count, 0)) / 1000.0 AS avg_elapsed_ms,
    qs.total_logical_reads AS total_logical_reads,
    qs.total_logical_reads / NULLIF(qs.execution_count, 0) AS avg_logical_reads,
    qs.total_logical_writes AS total_logical_writes,
    qs.execution_count,
    qs.creation_time AS plan_creation_time,
    qs.last_execution_time,
    DB_NAME(txt.dbid) AS database_name,
    SUBSTRING
    (
        txt.text,
        (qs.statement_start_offset / 2) + 1,
        (
            (
                CASE qs.statement_end_offset
                    WHEN -1 THEN DATALENGTH(txt.text)
                    ELSE qs.statement_end_offset
                END - qs.statement_start_offset
            ) / 2
        ) + 1
    ) AS statement_text,
    txt.text AS batch_text,
    plan.query_plan
FROM QueryStats AS qs
OUTER APPLY sys.dm_exec_sql_text(qs.sql_handle) AS txt
OUTER APPLY sys.dm_exec_query_plan(qs.plan_handle) AS plan
ORDER BY
    qs.total_worker_time DESC;
