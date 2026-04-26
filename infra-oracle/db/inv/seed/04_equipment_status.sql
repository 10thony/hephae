-- Seed: inv.equipment_status (lookup)
INSERT INTO inv.equipment_status (name)
SELECT src.name
FROM (
    SELECT 'In service' AS name FROM dual UNION ALL
    SELECT 'Available in pool' FROM dual UNION ALL
    SELECT 'Out for repair' FROM dual UNION ALL
    SELECT 'In maintenance window' FROM dual UNION ALL
    SELECT 'Quarantined / hold' FROM dual UNION ALL
    SELECT 'Retired / disposed' FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM inv.equipment_status es
    WHERE es.name = src.name
);
