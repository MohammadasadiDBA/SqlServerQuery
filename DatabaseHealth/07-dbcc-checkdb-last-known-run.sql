/*
Purpose: Show the last known successful DBCC CHECKDB date recorded in msdb.
Requirements: VIEW SERVER STATE is not typically needed; msdb read access required.
Caution: History can be purged. Absence of a row does not prove CHECKDB was never run.
*/
SELECT d.name AS database_name, d.state_desc,
       MAX(h.run_date) AS last_dbcc_checkdb_run_date
FROM sys.databases AS d
LEFT JOIN msdb.dbo.dbcc_lastKnownGood AS h ON h.database_id=d.database_id
GROUP BY d.name,d.state_desc
ORDER BY d.name;
-- Verify actual integrity-check coverage and job history; lastKnownGood is not a full audit trail.
