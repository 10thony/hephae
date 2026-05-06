-- Seed: inv.category (lookup)
SET DEFINE OFF
INSERT INTO inv.category (name)
SELECT src.name
FROM (
    SELECT 'Hand tools' AS name FROM dual UNION ALL
    SELECT 'Power tools & accessories' FROM dual UNION ALL
    SELECT 'PPE & safety' FROM dual UNION ALL
    SELECT 'Electrical & lighting' FROM dual UNION ALL
    SELECT 'HVAC & mechanical' FROM dual UNION ALL
    SELECT 'IT & AV hardware' FROM dual UNION ALL
    SELECT 'Ladders & access' FROM dual UNION ALL
    SELECT 'Consumables & fasteners' FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM inv.category c
    WHERE c.name = src.name
);
