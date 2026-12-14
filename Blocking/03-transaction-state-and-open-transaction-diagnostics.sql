/*
Purpose: Diagnose the current connection's transaction state and open transactions.
Requirements: VIEW SERVER STATE (or VIEW SERVER PERFORMANCE STATE on applicable SQL Server 2022 DMVs).
*/
SELECT @@SPID AS session_id, @@TRANCOUNT AS trancount, XACT_STATE() AS xact_state,
       CASE XACT_STATE() WHEN 1 THEN 'Active and committable'
                         WHEN -1 THEN 'Active but uncommittable; rollback required'
                         ELSE 'No active user transaction' END AS transaction_state;
SELECT
    st.session_id, s.login_name, s.host_name, s.program_name,
    at.transaction_id, at.name AS transaction_name,
    at.transaction_begin_time, at.transaction_type, at.transaction_state,
    dt.database_id, DB_NAME(dt.database_id) AS database_name,
    dt.database_transaction_log_bytes_used,
    dt.database_transaction_log_bytes_reserved
FROM sys.dm_tran_active_transactions AS at
JOIN sys.dm_tran_session_transactions AS st ON st.transaction_id=at.transaction_id
LEFT JOIN sys.dm_tran_database_transactions AS dt ON dt.transaction_id=at.transaction_id
LEFT JOIN sys.dm_exec_sessions AS s ON s.session_id=st.session_id
ORDER BY at.transaction_begin_time;
-- Msg 3902 (COMMIT without matching BEGIN): inspect @@TRANCOUNT/XACT_STATE before COMMIT.
