/*
    Title: Open Transactions by Session
    Category: Blocking / Transaction Troubleshooting
    Purpose:
      Lists active transactions, their start time and duration, associated
      sessions, client details, and the most recent input buffer.

    Requirements:
      SQL Server 2016+ and server-state DMV permissions.

    Cautions:
      - An old transaction is not automatically a problem; correlate it with
        blocking, log reuse waits, version-store usage, and application behavior.
      - Do not terminate a session without understanding rollback cost and impact.
      - The input buffer is the last submitted batch, not necessarily the exact
        statement currently holding locks.
*/

SET NOCOUNT ON;

SELECT
    st.session_id,
    s.login_name,
    s.host_name,
    s.program_name,
    s.status AS session_status,
    at.transaction_id,
    at.name AS transaction_name,
    at.transaction_begin_time,
    DATEDIFF(SECOND, at.transaction_begin_time, SYSDATETIME()) AS transaction_age_seconds,
    at.transaction_type,
    at.transaction_state,
    dt.database_id,
    DB_NAME(dt.database_id) AS database_name,
    dt.database_transaction_log_bytes_used,
    dt.database_transaction_log_bytes_reserved,
    ib.event_info AS last_input_buffer
FROM sys.dm_tran_active_transactions AS at
INNER JOIN sys.dm_tran_session_transactions AS st
    ON st.transaction_id = at.transaction_id
LEFT JOIN sys.dm_tran_database_transactions AS dt
    ON dt.transaction_id = at.transaction_id
LEFT JOIN sys.dm_exec_sessions AS s
    ON s.session_id = st.session_id
OUTER APPLY sys.dm_exec_input_buffer(st.session_id, NULL) AS ib
WHERE
    st.session_id <> @@SPID
ORDER BY
    at.transaction_begin_time;
