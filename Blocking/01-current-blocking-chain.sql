/*
    Title: Current Blocking Requests
    Category: Blocking / Troubleshooting
    Purpose:
      Lists blocked requests, their blockers, wait duration, wait resource,
      SQL text, and session details for both sides.

    Requirements:
      SQL Server 2016+ and server-state DMV permissions.

    Cautions:
      - This is a live snapshot. Blocking may disappear before investigation.
      - A blocking_session_id of -2, -3, -4 or -5 has special meanings;
        it is not always an ordinary user session.
      - Do not kill a session based only on this output. Identify the transaction,
        application owner, rollback impact, and business effect first.
*/

SET NOCOUNT ON;

SELECT
    r.session_id AS blocked_session_id,
    r.blocking_session_id,
    DB_NAME(r.database_id) AS database_name,
    r.wait_type,
    r.wait_time AS wait_time_ms,
    r.wait_resource,
    r.status AS blocked_request_status,
    blocked.login_name AS blocked_login,
    blocked.host_name AS blocked_host,
    blocked.program_name AS blocked_program,
    blocker.login_name AS blocker_login,
    blocker.host_name AS blocker_host,
    blocker.program_name AS blocker_program,
    blocked_sql.text AS blocked_batch_text,
    blocker_sql.text AS blocker_current_batch
FROM sys.dm_exec_requests AS r
LEFT JOIN sys.dm_exec_sessions AS blocked
    ON blocked.session_id = r.session_id
LEFT JOIN sys.dm_exec_sessions AS blocker
    ON blocker.session_id = r.blocking_session_id
OUTER APPLY sys.dm_exec_sql_text(r.sql_handle) AS blocked_sql
OUTER APPLY sys.dm_exec_sql_text
(
    (
        SELECT TOP (1) er.sql_handle
        FROM sys.dm_exec_requests AS er
        WHERE er.session_id = r.blocking_session_id
    )
) AS blocker_sql
WHERE
    r.blocking_session_id <> 0
ORDER BY
    r.wait_time DESC;
