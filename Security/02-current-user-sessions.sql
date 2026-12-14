/*
    Title: Current User Sessions and Connection Activity
    Category: Security / Monitoring
    Purpose:
      Shows connected user sessions, login, client host, application, client
      network address, session status, and currently running request metrics.

    Requirements:
      SQL Server 2016+ and appropriate server-state DMV permissions.

    Interpretation:
      - CONNECTED means a session currently exists.
      - A sleeping session can still be a valid pooled application connection.
      - This is not a historical login audit. For historical usage, configure
        SQL Server Audit, Extended Events, or another approved telemetry source.
*/

SET NOCOUNT ON;

SELECT
    s.session_id,
    s.login_name,
    s.original_login_name,
    s.status AS session_status,
    s.is_user_process,
    s.login_time,
    s.last_request_start_time,
    s.last_request_end_time,
    s.host_name,
    s.program_name,
    c.client_net_address,
    c.net_transport,
    c.auth_scheme,
    r.status AS request_status,
    r.command,
    DB_NAME(r.database_id) AS database_name,
    r.start_time AS request_start_time,
    r.total_elapsed_time AS elapsed_time_ms,
    r.cpu_time AS cpu_time_ms,
    r.logical_reads,
    r.reads,
    r.writes,
    r.wait_type,
    r.blocking_session_id,
    sqltext.text AS current_sql_text
FROM sys.dm_exec_sessions AS s
LEFT JOIN sys.dm_exec_connections AS c
    ON c.session_id = s.session_id
LEFT JOIN sys.dm_exec_requests AS r
    ON r.session_id = s.session_id
OUTER APPLY sys.dm_exec_sql_text(r.sql_handle) AS sqltext
WHERE
    s.is_user_process = 1
ORDER BY
    CASE WHEN r.session_id IS NULL THEN 1 ELSE 0 END,
    r.total_elapsed_time DESC,
    s.login_time DESC;
