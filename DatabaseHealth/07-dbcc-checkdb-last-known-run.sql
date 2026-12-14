/*
Purpose: Show the last known successful DBCC CHECKDB date recorded in msdb.
Requirements: VIEW SERVER STATE is not typically needed; msdb read access required.
Caution: History can be purged. Absence of a row does not prove CHECKDB was never run.
*/
SELECT d.name AS database_name, d.state_desc,
       h.lastKnownGood AS last_dbcc_checkdb_known_good
FROM sys.databases AS d
LEFT JOIN msdb.dbo.dbcc_lastKnownGood AS h ON h.dbid=d.database_id
ORDER BY d.name;
-- Verify actual integrity-check coverage and job history; lastKnownGood is not a full audit trail.
