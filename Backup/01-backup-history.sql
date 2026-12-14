/*
    Title: Database Backup History
    Category: Backup / Recovery
    Purpose:
      Reports recent full, differential, and transaction-log backups from msdb,
      including backup start/finish, duration, size, compression, and destination.

    Requirements:
      Access to msdb backup history tables.
      History is available only while retained in msdb.

    Notes:
      - This is backup history, not proof that a backup can be restored.
      - A successful restore test and CHECKSUM/VERIFYONLY policy are separate controls.
      - backup_size is the original backup size; compressed_backup_size is the
        stored backup size where available.
*/

SET NOCOUNT ON;

DECLARE @DaysBack int = 30;

SELECT
    bs.database_name,
    CASE bs.type
        WHEN 'D' THEN 'FULL'
        WHEN 'I' THEN 'DIFFERENTIAL'
        WHEN 'L' THEN 'LOG'
        ELSE bs.type
    END AS backup_type,
    bs.backup_start_date,
    bs.backup_finish_date,
    DATEDIFF(SECOND, bs.backup_start_date, bs.backup_finish_date) AS duration_seconds,
    CAST(bs.backup_size / 1048576.0 AS decimal(18,2)) AS backup_size_mb,
    CAST(bs.compressed_backup_size / 1048576.0 AS decimal(18,2)) AS compressed_size_mb,
    bs.has_backup_checksums,
    bs.is_copy_only,
    bmf.physical_device_name,
    bs.server_name,
    bs.machine_name
FROM msdb.dbo.backupset AS bs
LEFT JOIN msdb.dbo.backupmediafamily AS bmf
    ON bmf.media_set_id = bs.media_set_id
WHERE
    bs.backup_start_date >= DATEADD(DAY, -@DaysBack, GETDATE())
ORDER BY
    bs.backup_start_date DESC,
    bs.database_name;
