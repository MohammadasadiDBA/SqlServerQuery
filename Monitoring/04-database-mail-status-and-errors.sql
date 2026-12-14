/*
Purpose: Review Database Mail configuration, recent mail status, and event-log errors.
Requirements: DatabaseMailUserRole in msdb or suitable msdb read permissions.
Caution: Hide SMTP usernames/addresses before sharing output. Passwords are not exposed by SQL Server views.
*/
USE msdb;
SELECT a.account_id, a.name AS account_name, s.servertype, s.servername,
       s.port, s.enable_ssl, s.username
FROM dbo.sysmail_account AS a
LEFT JOIN dbo.sysmail_server AS s ON s.account_id=a.account_id
ORDER BY a.account_id;
SELECT p.profile_id, p.name AS profile_name, a.account_id, a.name AS account_name
FROM dbo.sysmail_profile AS p
LEFT JOIN dbo.sysmail_profileaccount AS pa ON pa.profile_id=p.profile_id
LEFT JOIN dbo.sysmail_account AS a ON a.account_id=pa.account_id
ORDER BY p.profile_id, a.account_id;
SELECT TOP (100) mailitem_id, profile_id, recipients, subject, sent_status,
       send_request_date, sent_date
FROM dbo.sysmail_allitems
ORDER BY send_request_date DESC;
SELECT TOP (200) log_id, event_type, log_date, description, process_id, mailitem_id
FROM dbo.sysmail_event_log
ORDER BY log_date DESC;
