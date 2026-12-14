/*
    Title: SQL Server Agent Failed Job History
    Category: Monitoring / SQL Agent
    Purpose:
      Lists recent failed SQL Agent job steps with job name, step, failure time,
      and message text.

    Requirements:
      Access to msdb job metadata and history.

    Notes:
      - SQL Agent history is retained according to msdb history settings.
      - A failed job step may be retried or followed by another action; inspect
        the complete job history and job configuration before diagnosing impact.
      - This query reports step failures (run_status = 0), not every job outcome.
*/

SET NOCOUNT ON;

DECLARE @DaysBack int = 14;

SELECT TOP (500)
    j.name AS job_name,
    h.step_id,
    h.step_name,
    msdb.dbo.agent_datetime(h.run_date, h.run_time) AS run_datetime,
    h.run_duration,
    h.sql_severity,
    h.message
FROM msdb.dbo.sysjobhistory AS h
INNER JOIN msdb.dbo.sysjobs AS j
    ON j.job_id = h.job_id
WHERE
    h.run_status = 0
    AND h.step_id > 0
    AND msdb.dbo.agent_datetime(h.run_date, h.run_time)
        >= DATEADD(DAY, -@DaysBack, GETDATE())
ORDER BY
    h.instance_id DESC;
