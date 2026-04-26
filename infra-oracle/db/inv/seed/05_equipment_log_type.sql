-- Seed: inv.equipment_log_type (lookup)
INSERT INTO inv.equipment_log_type (name)
SELECT src.name
FROM (
    SELECT 'Inspection / PM' AS name FROM dual UNION ALL
    SELECT 'Repair / corrective work' FROM dual UNION ALL
    SELECT 'Calibration' FROM dual UNION ALL
    SELECT 'Transfer / assignment' FROM dual UNION ALL
    SELECT 'Warranty / vendor service' FROM dual UNION ALL
    SELECT 'Install / decommission' FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM inv.equipment_log_type elt
    WHERE elt.name = src.name
);
