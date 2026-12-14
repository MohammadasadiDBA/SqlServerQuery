# SQL Server DBA Query Library

A practical, searchable collection of SQL Server diagnostic and operational scripts.

The repository is organized around recurring DBA tasks: performance troubleshooting, blocking and deadlocks, security auditing, Always On health, backup history, database capacity, wait statistics, and index analysis.

> **Safety first:** Review every script and test it in a non-production environment before production use. Most scripts are read-only, but DMV output can be expensive on very busy instances. Never run generated index recommendations or maintenance actions without workload analysis and a change plan.

## Repository map

| Area | Purpose |
|---|---|
| [Performance](Performance/) | Active and long-running requests, expensive cached queries, Query Store, buffer cache |
| [Blocking](Blocking/) | Blocking chains and open transactions |
| [Deadlocks](Deadlocks/) | Deadlock XML captured by the built-in system_health session |
| [Security](Security/) | Logins, active sessions, database users and permissions |
| [AlwaysOn](AlwaysOn/) | Availability Group and replica health |
| [Backup](Backup/) | Backup history and latest backup status |
| [Monitoring](Monitoring/) | Wait statistics and failed SQL Agent jobs |
| [DatabaseHealth](DatabaseHealth/) | File size, autogrowth, log utilization, isolation settings |
| [Indexes](Indexes/) | Missing-index investigation |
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

- TempDB diagnostics
- Database integrity-check history
- Backup retention and restore validation
- Server configuration and capacity baseline
- Extended Events deadlock event-file reader

## Disclaimer

This repository is a DBA reference library, not a substitute for change control, backups, workload testing, or production review. Review scripts before execution and remove environment-specific information before sharing results publicly.
