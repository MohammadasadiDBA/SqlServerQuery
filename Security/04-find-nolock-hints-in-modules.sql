/*
Purpose: Find stored module definitions containing NOLOCK / READUNCOMMITTED hints.
Requirements: VIEW DEFINITION on target database; execute in each database of interest.
Caution: Dynamic SQL, encrypted modules, ad-hoc batches, synonyms, and generated SQL may not be found.
*/
SELECT s.name AS schema_name, o.name AS object_name, o.type_desc,
       CASE WHEN m.definition LIKE '%NOLOCK%' THEN 'NOLOCK'
            WHEN m.definition LIKE '%READUNCOMMITTED%' THEN 'READUNCOMMITTED' END AS matched_hint,
       m.definition
FROM sys.sql_modules AS m
JOIN sys.objects AS o ON o.object_id=m.object_id
JOIN sys.schemas AS s ON s.schema_id=o.schema_id
WHERE m.definition LIKE '%NOLOCK%'
   OR m.definition LIKE '%READUNCOMMITTED%'
ORDER BY s.name,o.name;
-- NOLOCK permits dirty reads and can return missing/duplicate rows; it does not eliminate schema-stability locks.
-- Evaluate READ_COMMITTED_SNAPSHOT as a workload-level alternative, not as a blind text replacement.
