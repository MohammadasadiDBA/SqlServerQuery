/*
    Title: Database Users, Role Memberships and Explicit Permissions
    Category: Security / Database Permissions
    Purpose:
      Run in each target database to inventory database users, mapped server
      logins where available, database-role membership, and explicit permissions.

    Requirements:
      Run in the database being audited.
      Metadata visibility depends on the caller's permissions.

    Cautions:
      - Role membership and explicit GRANT/DENY permissions are different.
      - This does not evaluate every effective permission inherited through
        ownership, nested roles, schemas, or securable hierarchy.
      - Review DENY permissions and fixed database roles carefully.
*/

SET NOCOUNT ON;

SELECT
    DB_NAME() AS database_name,
    dp.name AS database_user,
    dp.type_desc AS user_type,
    dp.authentication_type_desc,
    dp.default_schema_name,
    sp.name AS mapped_login,
    dp.create_date,
    dp.modify_date,
    rolep.name AS database_role
FROM sys.database_principals AS dp
LEFT JOIN sys.server_principals AS sp
    ON dp.sid = sp.sid
LEFT JOIN sys.database_role_members AS drm
    ON drm.member_principal_id = dp.principal_id
LEFT JOIN sys.database_principals AS rolep
    ON rolep.principal_id = drm.role_principal_id
WHERE
    dp.type IN ('S', 'U', 'G', 'E', 'X')
    AND dp.name NOT IN ('dbo', 'guest', 'INFORMATION_SCHEMA', 'sys')
ORDER BY
    dp.name,
    rolep.name;

SELECT
    DB_NAME() AS database_name,
    USER_NAME(grantee_principal_id) AS grantee,
    state_desc,
    permission_name,
    class_desc,
    OBJECT_SCHEMA_NAME(major_id) AS schema_name,
    OBJECT_NAME(major_id) AS object_name,
    minor_id
FROM sys.database_permissions
ORDER BY
    grantee,
    class_desc,
    permission_name;
