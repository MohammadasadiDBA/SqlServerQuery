/*
    Title: Latest Backup Status per Database
    Category: Backup / Recovery
    Purpose:
      Returns the most recent full, differential, and log backup time for each
      database known to the instance.

    Requirements:
      Access to sys.databases and msdb backup history.

    Notes:
      - SIMPLE recovery databases do not normally have transaction-log backups.
      - A missing history row may mean no backup, purged msdb history, or a database
        that was recently attached/restored.
      - This report does not validate backup files or restore capability.
*/

SET NOCOUNT ON;

;WITH LastBackups AS
(
    SELECT
        bs.database_name,
        MAX(CASE WHEN bs.type = 'D' THEN bs.backup_finish_date END) AS last_full_backup,
        MAX(CASE WHEN bs.type = 'I' THEN bs.backup_finish_date END) AS last_diff_backup,
        MAX(CASE WHEN bs.type = 'L' THEN bs.backup_finish_date END) AS last_log_backup
    FROM msdb.dbo.backupset AS bs
    GROUP BY
        bs.database_name
)
SELECT
    d.name AS database_name,
    d.state_desc,
    d.recovery_model_desc,
    lb.last_full_backup,
    lb.last_diff_backup,
    lb.last_log_backup,
    DATEDIFF(HOUR, lb.last_full_backup, GETDATE()) AS hours_since_full,
    DATEDIFF(HOUR, lb.last_diff_backup, GETDATE()) AS hours_since_diff,
    DATEDIFF(HOUR, lb.last_log_backup, GETDATE()) AS hours_since_log
FROM sys.databases AS d
LEFT JOIN LastBackups AS lb
    ON lb.database_name = d.name
WHERE
    d.database_id > 4
ORDER BY
    d.name;
