-- Seed: inv.role (lookup)
INSERT INTO inv.role (name)
SELECT src.name
FROM (
    SELECT 'System administrator' AS name FROM dual UNION ALL
    SELECT 'Inventory manager' FROM dual UNION ALL
    SELECT 'Warehouse lead' FROM dual UNION ALL
    SELECT 'Field technician' FROM dual UNION ALL
    SELECT 'Auditor (read-only)' FROM dual UNION ALL
    SELECT 'Service desk' FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM inv.role r
    WHERE r.name = src.name
);
