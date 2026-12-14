/*
    Title: Missing Index DMV Recommendations
    Category: Indexes / Performance
    Purpose:
      Displays missing-index suggestions accumulated by the optimizer, ranked
      using the DMV impact estimate.

    Requirements:
      Server-state DMV permissions.

    Critical cautions:
      - These are hypotheses, not instructions to create indexes blindly.
      - Suggestions are volatile and reset after restart or metadata eviction.
      - The same table may have overlapping recommendations; consolidate them.
      - Consider write overhead, storage, existing indexes, key order, included
        columns, filtered indexes, and Query Store workload evidence.
      - Validate with actual execution plans and representative testing.
*/

SET NOCOUNT ON;

SELECT TOP (100)
    DB_NAME(mid.database_id) AS database_name,
    OBJECT_SCHEMA_NAME(mid.object_id, mid.database_id) AS schema_name,
    OBJECT_NAME(mid.object_id, mid.database_id) AS table_name,
    migs.user_seeks,
    migs.user_scans,
    migs.avg_total_user_cost,
    migs.avg_user_impact,
    CAST
    (
        migs.avg_total_user_cost *
        (migs.avg_user_impact / 100.0) *
        (migs.user_seeks + migs.user_scans)
        AS decimal(18,2)
    ) AS estimated_benefit,
    mid.equality_columns,
    mid.inequality_columns,
    mid.included_columns,
    '/* Review and design manually before creating */' AS recommendation_note
FROM sys.dm_db_missing_index_group_stats AS migs
INNER JOIN sys.dm_db_missing_index_groups AS mig
    ON mig.index_group_handle = migs.group_handle
INNER JOIN sys.dm_db_missing_index_details AS mid
    ON mid.index_handle = mig.index_handle
WHERE
    mid.database_id IS NOT NULL
ORDER BY
    estimated_benefit DESC;
