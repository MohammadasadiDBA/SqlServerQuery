/*
Purpose: Capture SQL Server instance identity and database inventory.
Requirements: VIEW ANY DATABASE plus metadata visibility; some properties may be NULL by edition/version.
*/
SELECT
    @@SERVERNAME AS server_name,
    SERVERPROPERTY('MachineName') AS machine_name,
    SERVERPROPERTY('InstanceName') AS instance_name,
    SERVERPROPERTY('ProductVersion') AS product_version,
    SERVERPROPERTY('ProductLevel') AS product_level,
    SERVERPROPERTY('Edition') AS edition,
    SERVERPROPERTY('EngineEdition') AS engine_edition,
    SERVERPROPERTY('ProductUpdateLevel') AS product_update_level,
    GETDATE() AS collected_at;
SELECT
    d.name, d.database_id, d.state_desc, d.recovery_model_desc,
    d.compatibility_level, d.collation_name, d.user_access_desc,
    d.is_read_only, d.is_auto_close_on, d.is_auto_shrink_on,
    d.page_verify_option_desc, d.create_date
FROM sys.databases AS d
ORDER BY d.database_id;
