/*
Purpose: Find SQL Agent jobs and job steps that invoke backup cleanup procedures/utilities.
Requirements: SQLAgentReaderRole or read access to msdb job metadata.
Caution: This is discovery only; it does not delete files. Review command text and paths manually.
*/
USE msdb;
SELECT j.name AS job_name, s.step_id, s.step_name, s.subsystem, s.database_name,
       s.command, j.enabled
FROM dbo.sysjobs AS j
JOIN dbo.sysjobsteps AS s ON s.job_id=j.job_id
WHERE s.command LIKE '%xp_delete_file%'
   OR s.command LIKE '%Maintenance Cleanup%'
   OR s.command LIKE '%Cleanup%'
   OR s.command LIKE '%PowerShell%'
ORDER BY j.name, s.step_id;
-- SQL Server Maintenance Cleanup Task (file cleanup) is different from Clean Up History
-- (which purges SQL Agent / maintenance-plan history metadata).
