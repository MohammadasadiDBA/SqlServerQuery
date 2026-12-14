/*
    Title: Deadlock XML Events from system_health
    Category: Blocking / Deadlocks
    Purpose:
      Reads deadlock XML reports captured by the built-in system_health
      Extended Events session from its in-memory ring buffer.

    Requirements:
      SQL Server 2012+ with system_health session running.
      Server-state DMV permissions.

    Notes:
      - Ring-buffer data is limited and can be overwritten.
      - For long-term deadlock history, configure a dedicated Extended Events
        session writing to an event_file target.
      - Review deadlock XML for victim, process list, resource list, indexes,
        statements, and transaction context before changing application code
        or indexes.
*/

SET NOCOUNT ON;

;WITH TargetData AS
(
    SELECT
        CAST(t.target_data AS xml) AS target_xml
    FROM sys.dm_xe_session_targets AS t
    INNER JOIN sys.dm_xe_sessions AS s
        ON s.address = t.event_session_address
    WHERE
        s.name = N'system_health'
        AND t.target_name = N'ring_buffer'
)
SELECT
    DeadlockEvent.value('@timestamp', 'datetime2(3)') AS event_time_utc,
    DeadlockEvent.query('(data/value/deadlock)[1]') AS deadlock_xml
FROM TargetData
CROSS APPLY target_xml.nodes
(
    '/RingBufferTarget/event[@name="xml_deadlock_report"]'
) AS X(DeadlockEvent)
ORDER BY
    event_time_utc DESC;
