/*
Purpose: Find cached statements matching a text fragment or query_hash and compare runtime metrics.
Requirements: VIEW SERVER STATE (SQL Server 2019 and earlier); SQL Server 2022 may require
VIEW SERVER PERFORMANCE STATE for performance DMVs.
Caution: Plan cache is transient and aggregates executions since compilation, not a complete history.
*/
DECLARE @SearchText nvarchar(4000) = NULL; -- e.g. N'Orders'
DECLARE @QueryHash varbinary(8) = NULL;    -- optionally paste 0x... query_hash
SELECT TOP (100)
    qs.query_hash, qs.query_plan_hash, qs.plan_handle,
    qs.execution_count,
    CAST(qs.total_elapsed_time / 1000.0 AS decimal(18,2)) AS total_elapsed_ms,
    CAST(qs.total_elapsed_time / NULLIF(qs.execution_count,0) / 1000.0 AS decimal(18,2)) AS avg_elapsed_ms,
    CAST(qs.total_worker_time / NULLIF(qs.execution_count,0) / 1000.0 AS decimal(18,2)) AS avg_cpu_ms,
    qs.total_logical_reads / NULLIF(qs.execution_count,0) AS avg_logical_reads,
    qs.total_physical_reads / NULLIF(qs.execution_count,0) AS avg_physical_reads,
    qs.last_execution_time,
    DB_NAME(st.dbid) AS database_name,
    SUBSTRING(st.text, (qs.statement_start_offset/2)+1,
      ((CASE qs.statement_end_offset WHEN -1 THEN DATALENGTH(st.text) ELSE qs.statement_end_offset END
        - qs.statement_start_offset)/2)+1) AS statement_text,
    qp.query_plan
FROM sys.dm_exec_query_stats AS qs
CROSS APPLY sys.dm_exec_sql_text(qs.sql_handle) AS st
OUTER APPLY sys.dm_exec_query_plan(qs.plan_handle) AS qp
WHERE (@QueryHash IS NULL OR qs.query_hash = @QueryHash)
  AND (@SearchText IS NULL OR st.text LIKE N'%' + @SearchText + N'%')
ORDER BY qs.total_elapsed_time DESC;
