/*
    Title: Buffer Cache Usage by Database
    Category: Performance / Memory
    Purpose:
      Estimates how much of the SQL Server buffer pool is currently occupied
      by pages belonging to each database.

    Requirements:
      SQL Server 2016+ and server-state DMV permissions.

    Notes:
      - Each page is 8 KB; this query reports cached page count and estimated MB.
      - This is a point-in-time cache composition, not total database size.
      - A large cache footprint is not inherently bad; correlate with workload
        and memory pressure.
      - Object-level attribution is intentionally omitted for portability.
*/

SET NOCOUNT ON;

SELECT
    DB_NAME(database_id) AS database_name,
    COUNT_BIG(*) AS cached_pages,
    CAST(COUNT_BIG(*) * 8.0 / 1024 AS decimal(18,2)) AS cached_size_mb
FROM sys.dm_os_buffer_descriptors
WHERE
    database_id <> 32767
GROUP BY
    database_id
ORDER BY
    cached_size_mb DESC;
