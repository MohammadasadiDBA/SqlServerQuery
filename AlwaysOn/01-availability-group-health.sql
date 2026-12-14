/*
    Title: Always On Availability Group Health
    Category: High Availability / Always On
    Purpose:
      Reports AG name, replica role, connection state, synchronization health,
      availability mode, failover mode, and per-database synchronization queues.

    Requirements:
      SQL Server 2016+ with Always On enabled.
      Run on a replica with sufficient metadata visibility.

    Notes:
      - Queue sizes are in KB.
      - A NULL queue value can mean the DMV does not expose a value for that role
        or state; do not interpret NULL as zero.
      - ASYNCHRONOUS_COMMIT replicas are not expected to remain SYNCHRONIZED
        in the same way as synchronous replicas.
      - Validate data movement state and actual RPO/RTO before declaring DR healthy.
*/

SET NOCOUNT ON;

SELECT
    ag.name AS availability_group_name,
    ar.replica_server_name,
    ars.role_desc,
    ar.availability_mode_desc,
    ar.failover_mode_desc,
    ars.connected_state_desc,
    ars.operational_state_desc,
    ars.recovery_health_desc,
    ars.synchronization_health_desc AS replica_synchronization_health,
    adc.database_name,
    drs.is_local,
    drs.is_primary_replica,
    drs.synchronization_state_desc,
    drs.synchronization_health_desc AS database_synchronization_health,
    drs.database_state_desc,
    drs.log_send_queue_size,
    drs.log_send_rate,
    drs.redo_queue_size,
    drs.redo_rate,
    drs.last_commit_time
FROM sys.availability_groups AS ag
INNER JOIN sys.availability_replicas AS ar
    ON ar.group_id = ag.group_id
LEFT JOIN sys.dm_hadr_availability_replica_states AS ars
    ON ars.replica_id = ar.replica_id
LEFT JOIN sys.availability_databases_cluster AS adc
    ON adc.group_id = ag.group_id
LEFT JOIN sys.dm_hadr_database_replica_states AS drs
    ON drs.replica_id = ar.replica_id
    AND drs.group_database_id = adc.group_database_id
ORDER BY
    ag.name,
    ar.replica_server_name,
    adc.database_name;
