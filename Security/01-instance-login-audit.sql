/*
    Title: Instance Login and Server Role Audit
    Category: Security / Login Management
    Purpose:
      Lists SQL and Windows logins, enabled/disabled state, create/modify dates,
      default database, SQL-login password policy flags, and server-role memberships.

    Requirements:
      SQL Server 2016+.
      Metadata visibility is permission-dependent. VIEW ANY DEFINITION and
      appropriate security permissions may be required for a complete inventory.

    Important:
      is_disabled = 0 means the login is enabled; it does NOT prove that it is
      actively used. Current sessions and historical login activity are separate
      questions and require separate evidence.
*/

SET NOCOUNT ON;

SELECT
    sp.name AS login_name,
    sp.type_desc AS principal_type,
    sp.is_disabled,
    CASE WHEN sp.is_disabled = 1 THEN 'DISABLED' ELSE 'ENABLED' END AS login_state,
    sp.create_date,
    sp.modify_date,
    sp.default_database_name,
    sp.default_language_name,
    sl.is_policy_checked,
    sl.is_expiration_checked,
    roles.name AS server_role
FROM sys.server_principals AS sp
LEFT JOIN sys.sql_logins AS sl
    ON sl.principal_id = sp.principal_id
LEFT JOIN sys.server_role_members AS srm
    ON srm.member_principal_id = sp.principal_id
LEFT JOIN sys.server_principals AS roles
    ON roles.principal_id = srm.role_principal_id
WHERE
    sp.type IN ('S', 'U', 'G', 'E', 'X')
    AND sp.name NOT LIKE '##%'
ORDER BY
    sp.name,
    roles.name;
