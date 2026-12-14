/*
Purpose: Inspect per-database synchronization state, queues, and replica role.
Requirements: VIEW SERVER STATE / VIEW SERVER PERFORMANCE STATE as applicable.
Run on each replica for a complete picture; rows/values can differ by replica.
*/
SELECT
    ag.name AS ag_name, ar.replica_server_name, ars.role_desc,
    adc.database_name, drs.is_local, drs.synchronization_state_desc,
    drs.synchronization_health_desc, drs.database_state_desc,
    drs.is_suspended, drs.suspend_reason_desc,
    drs.log_send_queue_size, drs.log_send_rate,
    drs.redo_queue_size, drs.redo_rate,
    drs.last_sent_time, drs.last_received_time, drs.last_hardened_time,
    drs.last_redone_time
FROM sys.dm_hadr_database_replica_states AS drs
JOIN sys.availability_replicas AS ar ON ar.replica_id=drs.replica_id
JOIN sys.availability_groups AS ag ON ag.group_id=ar.group_id
LEFT JOIN sys.dm_hadr_availability_replica_states AS ars
  ON ars.replica_id=drs.replica_id AND ars.is_local=1
LEFT JOIN sys.availability_databases_cluster AS adc
  ON adc.group_id=drs.group_id AND adc.group_database_id=drs.group_database_id
ORDER BY ag.name,adc.database_name,ar.replica_server_name;
