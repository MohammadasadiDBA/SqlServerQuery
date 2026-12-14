/*
    Title: Database Isolation Settings
    Category: Database Health / Configuration
    Purpose:
      Inventories ALLOW_SNAPSHOT_ISOLATION and READ_COMMITTED_SNAPSHOT settings
      for databases on the instance.

    Requirements:
      SQL Server 2016+ and visibility of sys.databases.

    Notes:
      - ALLOW_SNAPSHOT_ISOLATION controls explicit SNAPSHOT transactions.
      - READ_COMMITTED_SNAPSHOT changes READ COMMITTED behavior to use row versions.
      - Enabling either option can have operational implications, including
        version-store growth in TempDB (or the persistent version store when
        Accelerated Database Recovery is enabled).
      - This script only reports settings; it does not change them.
*/

SET NOCOUNT ON;

SELECT
    name AS database_name,
    state_desc,
    snapshot_isolation_state_desc,
    is_read_committed_snapshot_on,
    recovery_model_desc,
    is_accelerated_database_recovery_on
FROM sys.databases
ORDER BY
    name;
