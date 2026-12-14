/*
    Title: Instance Wait Statistics
    Category: Monitoring / Performance
    Purpose:
      Summarizes cumulative wait time by wait type, excluding common background
      and idle waits. Use it to identify broad workload pressure areas.

    Requirements:
      Server-state DMV permissions.

    Critical interpretation:
      - These counters are cumulative since SQL Server startup or the last reset.
      - Take two snapshots over a representative interval for actionable deltas.
      - High wait time alone does not prove a problem; correlate with workload,
        throughput, CPU, storage latency, blocking, and wait-specific symptoms.
      - Do not clear wait statistics on production just to make this report look clean.
*/

SET NOCOUNT ON;

SELECT TOP (50)
    wait_type,
    waiting_tasks_count,
    wait_time_ms,
    signal_wait_time_ms,
    wait_time_ms - signal_wait_time_ms AS resource_wait_time_ms,
    CAST
    (
        100.0 * wait_time_ms /
        NULLIF(SUM(wait_time_ms) OVER (), 0)
        AS decimal(6,2)
    ) AS pct_total_wait_time
FROM sys.dm_os_wait_stats
WHERE
    wait_type NOT LIKE 'SLEEP%'
    AND wait_type NOT IN
    (
        'BROKER_EVENTHANDLER',
        'BROKER_RECEIVE_WAITFOR',
        'BROKER_TASK_STOP',
        'BROKER_TO_FLUSH',
        'CHECKPOINT_QUEUE',
        'CLR_AUTO_EVENT',
        'CLR_MANUAL_EVENT',
        'DISPATCHER_QUEUE_SEMAPHORE',
        'FT_IFTS_SCHEDULER_IDLE_WAIT',
        'LAZYWRITER_SLEEP',
        'LOGMGR_QUEUE',
        'REQUEST_FOR_DEADLOCK_SEARCH',
        'RESOURCE_QUEUE',
        'SQLTRACE_BUFFER_FLUSH',
        'WAITFOR',
        'XE_TIMER_EVENT',
        'XE_DISPATCHER_WAIT',
        'HADR_FILESTREAM_IOMGR_IOCOMPLETION',
        'SP_SERVER_DIAGNOSTICS_SLEEP'
    )
    AND wait_time_ms > 0
ORDER BY
    wait_time_ms DESC;
