# SQL Server DBA Query Library

A practical, searchable collection of SQL Server diagnostic and operational scripts.

The repository is organized around recurring DBA tasks: performance troubleshooting, blocking and deadlocks, security auditing, Always On health, backup history, database capacity, wait statistics, and index analysis.

> **Safety first:** Review every script and test it in a non-production environment before production use. Most scripts are read-only, but DMV output can be expensive on very busy instances. Never run generated index recommendations or maintenance actions without workload analysis and a change plan.

## Repository map

| Area | Purpose |
|---|---|
| [Performance](Performance/) | Active/slow requests, plan cache, query hash, Query Store, buffer cache, STATISTICS IO/TIME |
| [Blocking](Blocking/) | Blocking chains, open transactions, transaction state (@@TRANCOUNT / XACT_STATE) |
| [Deadlocks](Deadlocks/) | Deadlock XML captured by the built-in system_health session |
| [Security](Security/) | Instance login/permission audit, active sessions, database users/permissions, NOLOCK usage scan |
| [AlwaysOn](AlwaysOn/) | Availability Group health and per-database synchronization/queue details |
| [Backup](Backup/) | Backup history, latest backup status, cleanup job discovery (no deletion) |
| [Monitoring](Monitoring/) | Wait statistics, TempDB, SQL Agent history, Database Mail diagnostics |
| [DatabaseHealth](DatabaseHealth/) | Instance/database inventory, file/log health, table/index space, isolation, CHECKDB history, shrink pre-checks, large-table column pre-check |
| [Indexes](Indexes/) | Missing-index investigation, fragmentation and usage counters |
| [Templates](Templates/) | Reusable query documentation template |

## Quick start

1. Open a script in SSMS or Azure Data Studio.
2. Read the **Purpose**, **Requirements**, and **Cautions** comments at the top.
3. Set any database, time, or threshold parameters.
4. Execute the script with the least-privileged account that has the required DMV permissions.
5. Save findings with the server name, collection time, and relevant workload context.

## Permissions

Depending on SQL Server version, diagnostic DMVs may require:
- SQL Server 2019 and earlier: commonly `VIEW SERVER STATE`.
- SQL Server 2022 and later: some performance DMVs require `VIEW SERVER PERFORMANCE STATE`; other views may still require `VIEW SERVER STATE`.
- Query Store reports require access to the target database and Query Store to be enabled.

Use the specific permission documented in each script. Avoid granting `sysadmin` just to run diagnostic queries.

## Compatibility

Scripts target SQL Server 2016+ unless stated otherwise. Version-specific features are called out in the individual file. Always validate against your exact SQL Server build and edition.

## Conventions

- File names are descriptive and numbered within each topic.
- Scripts are read-only unless explicitly documented otherwise.
- Time values are returned in the SQL Server host's local time unless stated otherwise.
- Plan-cache and DMV data are transient and may be cleared by restart, cache eviction, failover, or manual reset.
- Query Store is preferred for durable historical analysis when it is enabled and appropriately configured.

## Planned additions

- Backup retention policy planner and restore validation workflow
- Extended Events deadlock event-file reader
- Cross-instance collection and comparison reports

## Disclaimer

This repository is a DBA reference library, not a substitute for change control, backups, workload testing, or production review. Review scripts before execution and remove environment-specific information before sharing results publicly.


## Coverage based on recurring DBA questions

The library also includes query patterns requested in earlier troubleshooting sessions:
- Active versus connected logins, current sessions, currently executing requests, and slow-query identification.
- Query Store versus plan-cache history, query hashes, execution plans, CPU, elapsed time, and logical/physical reads.
- Buffer Pool and table/index allocation analysis; STATISTICS IO / STATISTICS TIME.
- Transaction state, isolation level, Snapshot Isolation, and RCSI configuration.
- TempDB allocation, SQL Agent job history, Database Mail errors, and backup-cleanup job discovery.
- NOLOCK hint inventory, Availability Group per-database queues, CHECKDB last-known-good metadata, and large-table column-addition pre-checks.

This is a curated set based on conversation context available to the assistant, not a guarantee that every historical chat or every query ever discussed has been exhaustively indexed. New query requests can be added as they arise.
