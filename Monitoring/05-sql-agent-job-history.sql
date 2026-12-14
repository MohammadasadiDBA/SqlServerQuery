/*
Purpose: Report recent SQL Agent job outcomes and failed steps.
Requirements: SQLAgentReaderRole in msdb or equivalent.
*/
USE msdb;
SELECT TOP (500)
    j.name AS job_name, h.step_id, h.step_name,
    msdb.dbo.agent_datetime(h.run_date,h.run_time) AS run_datetime,
    h.run_duration,
    CASE h.run_status WHEN 0 THEN 'Failed' WHEN 1 THEN 'Succeeded'
      WHEN 2 THEN 'Retry' WHEN 3 THEN 'Canceled' WHEN 4 THEN 'In Progress' END AS run_status,
    h.message
FROM dbo.sysjobhistory AS h
JOIN dbo.sysjobs AS j ON j.job_id=h.job_id
WHERE h.step_id > 0
ORDER BY h.instance_id DESC;
