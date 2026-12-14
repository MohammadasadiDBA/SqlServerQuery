/*
    Title: Long-Running Requests Above a Threshold
    Category: Performance / Troubleshooting
    Purpose:
      Finds currently executing user requests whose elapsed time exceeds
      a configurable threshold (default: 5 seconds).

    Requirements:
      SQL Server 2016+ and server-state DMV permissions.

    Notes:
      - This captures requests that are running at the moment of execution.
      - It does not find queries that ran slowly in the past and have completed.
      - Use Query Store or a monitoring solution for historical slow-query analysis.
      - Increase the threshold or filter by database during busy periods.
*/

SET NOCOUNT ON;

DECLARE @ThresholdSeconds int = 5;
DECLARE @DatabaseName sysname = NULL; -- NULL = all databases

SELECT
    r.session_id,
    s.login_name,
    s.host_name,
    s.program_name,
    DB_NAME(r.database_id) AS database_name,
    r.status,
    r.command,
    r.start_time,
    CAST(r.total_elapsed_time / 1000.0 AS decimal(18,2)) AS elapsed_seconds,
    CAST(r.cpu_time / 1000.0 AS decimal(18,2)) AS cpu_seconds,
    r.logical_reads,
    r.reads,
    r.writes,
    r.wait_type,
    r.wait_time AS wait_time_ms,
    r.blocking_session_id,
    SUBSTRING
    (
        st.text,
        (r.statement_start_offset / 2) + 1,
        (
            (
                CASE r.statement_end_offset
                    WHEN -1 THEN DATALENGTH(st.text)
                    ELSE r.statement_end_offset
                END - r.statement_start_offset
            ) / 2
        ) + 1
    ) AS running_statement,
    st.text AS batch_text
FROM sys.dm_exec_requests AS r
INNER JOIN sys.dm_exec_sessions AS s
    ON s.session_id = r.session_id
OUTER APPLY sys.dm_exec_sql_text(r.sql_handle) AS st
WHERE
    r.session_id <> @@SPID
    AND s.is_user_process = 1
    AND r.total_elapsed_time >= @ThresholdSeconds * 1000
    AND (@DatabaseName IS NULL OR DB_NAME(r.database_id) = @DatabaseName)
ORDER BY
    r.total_elapsed_time DESC;
