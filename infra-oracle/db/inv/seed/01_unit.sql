-- Seed: inv.unit (lookup)
-- Conventional UOMs for MRO and facility inventory
INSERT INTO inv.unit (name)
SELECT src.name
FROM (
    SELECT 'Each' AS name FROM dual UNION ALL
    SELECT 'Box' FROM dual UNION ALL
    SELECT 'Case' FROM dual UNION ALL
    SELECT 'Pallet' FROM dual UNION ALL
    SELECT 'Liter' FROM dual UNION ALL
    SELECT 'Kilogram' FROM dual
) src
WHERE NOT EXISTS (
    SELECT 1
    FROM inv.unit u
    WHERE u.name = src.name
);
