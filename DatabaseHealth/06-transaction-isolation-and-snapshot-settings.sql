/*
Purpose: Inspect database isolation options and the current session isolation level.
Requirements: VIEW ANY DATABASE; run session query in the relevant connection.
*/
SELECT name, is_read_committed_snapshot_on, snapshot_isolation_state_desc,
       is_auto_update_stats_on, is_auto_update_stats_async_on
FROM sys.databases
ORDER BY name;
SELECT
    s.session_id, s.login_name, s.host_name, s.program_name,
    s.transaction_isolation_level,
    CASE s.transaction_isolation_level
      WHEN 0 THEN 'Unspecified' WHEN 1 THEN 'Read Uncommitted'
      WHEN 2 THEN 'Read Committed' WHEN 3 THEN 'Repeatable Read'
      WHEN 4 THEN 'Serializable' WHEN 5 THEN 'Snapshot' END AS isolation_level_desc
FROM sys.dm_exec_sessions AS s
WHERE s.session_id = @@SPID;
-- Snapshot Isolation must be enabled per database before SET TRANSACTION ISOLATION LEVEL SNAPSHOT.
-- READ_COMMITTED_SNAPSHOT changes READ COMMITTED semantics at database level.
