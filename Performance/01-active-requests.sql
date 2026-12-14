/*
    Title: Active Requests - Current Running Queries
    Category: Performance / Troubleshooting
    Purpose:
      Shows requests currently executing, including elapsed time, CPU,
      logical reads, wait information, blocking session, SQL text and plan.

    Requirements:
      SQL Server 2016+.
      SQL Server 2019 and earlier: VIEW SERVER STATE.
      SQL Server 2022+: VIEW SERVER PERFORMANCE STATE may be required
      for performance DMVs; validate exact permissions for your build.

    Notes:
      - This is a point-in-time view, not historical query monitoring.
      - elapsed_time and CPU time are in milliseconds.
      - A request can finish before you inspect its details.
      - Filter out your own diagnostic session if required.
*/

SET NOCOUNT ON;

SELECT
    r.session_id,
    s.login_name,
    s.host_name,
    s.program_name,
    DB_NAME(r.database_id) AS database_name,
    r.status AS request_status,
    r.command,
    r.start_time,
    r.total_elapsed_time AS elapsed_time_ms,
    r.cpu_time AS cpu_time_ms,
    r.logical_reads,
    r.reads,
    r.writes,
    r.wait_type,
    r.wait_time AS wait_time_ms,
    r.wait_resource,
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
    st.text AS batch_text,
    qp.query_plan
FROM sys.dm_exec_requests AS r
INNER JOIN sys.dm_exec_sessions AS s
    ON s.session_id = r.session_id
OUTER APPLY sys.dm_exec_sql_text(r.sql_handle) AS st
OUTER APPLY sys.dm_exec_query_plan(r.plan_handle) AS qp
WHERE
    r.session_id <> @@SPID
    AND s.is_user_process = 1
ORDER BY
    r.total_elapsed_time DESC,
    r.cpu_time DESC;
