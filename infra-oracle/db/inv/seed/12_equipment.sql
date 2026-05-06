-- Seed: inv.equipment (inherits inv.item)
SET DEFINE OFF
INSERT INTO inv.equipment (
    sku, name, description, category_id, unit_id, reorder_qty,
    serial_no, model, manufacturer, purchase_date, warranty_exp, location, status_id, assigned_to
)
SELECT
    s.sku, s.name, s.d, c.category_id, u.unit_id, s.reorder,
    s.serial, s.model, s.mfr, TO_DATE(s.purch, 'YYYY-MM-DD'), TO_DATE(s.warr, 'YYYY-MM-DD'), s.loc, es.status_id, usr.user_id
FROM (
    SELECT 'EQ-LADDER-10FT-001' AS sku, '10 ft fibreglass stepladder' AS name, 'Type IA, 300 lb rating; facility pool' AS d, 'Ladders & access' AS cat, 'Each' AS un, 0 AS reorder, 'LDG-10FG-2021-00042' AS serial, 'F7100-10' AS model, 'Louisville Ladder' AS mfr, '2021-04-12' AS purch, '2026-04-12' AS warr, 'Warehouse A - rack B2' AS loc, 'In service' AS status, 'lchan' AS assign_username FROM dual UNION ALL
    SELECT 'EQ-DMM-FLUKE-179', 'Fluke 179 true RMS multimeter', 'Calibrated; issued to field kit', 'Electrical & lighting', 'Each', 0, 'FLK-179-7XQR18', '179', 'Fluke', '2023-08-01', '2025-12-15', 'Truck-02 tool locker', 'In maintenance window', 'druiz' FROM dual UNION ALL
    SELECT 'EQ-LTTRUCK-12', 'Bosch 18V combi drill', 'Spare from pool; no assignee', 'Power tools & accessories', 'Each', 0, 'BSH-18V-CLM-9K1', 'GSB 18V-50', 'Bosch', '2020-11-20', NULL, 'Crib inventory', 'Available in pool', NULL FROM dual
) s
JOIN inv.category c ON c.name = s.cat
JOIN inv.unit u ON u.name = s.un
JOIN inv.equipment_status es ON es.name = s.status
LEFT JOIN inv."user" usr ON LOWER(usr.username) = LOWER(s.assign_username)
WHERE NOT EXISTS (
    SELECT 1
    FROM inv.equipment e
    WHERE e.serial_no = s.serial
);
