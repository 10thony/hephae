-- Seed: inv.equipment_log
INSERT INTO inv.equipment_log (equipment_id, log_type_id, log_note, logged_by, logged_at)
SELECT e.item_id, lt.log_type_id, n.note, u.user_id, TO_TIMESTAMP_TZ(n.at, 'YYYY-MM-DD HH24:MI:SS TZH:TZM')
FROM (
    SELECT 'EQ-DMM-FLUKE-179' AS sku, 'Calibration' AS type_name, 'Annual cal due; sent to metrology. Expected return 5 business days.' AS note, 'jpatel' AS user_name, '2025-12-01 14:10:00 +00:00' AS at FROM dual UNION ALL
    SELECT 'EQ-LADDER-10FT-001', 'Inspection / PM', 'Pre-use visual + label check; no defects noted.', 'lchan', '2025-11-20 08:45:00 +00:00' FROM dual UNION ALL
    SELECT 'EQ-LTTRUCK-12', 'Transfer / assignment', 'Moved from site 7 to central crib; updated location in CMMS.', 'morgan.a', '2025-10-02 16:30:00 +00:00' FROM dual
) n
JOIN inv.equipment e ON e.sku = n.sku
JOIN inv.equipment_log_type lt ON lt.name = n.type_name
JOIN inv."user" u ON LOWER(u.username) = LOWER(n.user_name)
WHERE NOT EXISTS (
    SELECT 1
    FROM inv.equipment_log el
    WHERE el.equipment_id = e.item_id
      AND el.log_type_id = lt.log_type_id
      AND el.logged_by = u.user_id
      AND el.logged_at = TO_TIMESTAMP_TZ(n.at, 'YYYY-MM-DD HH24:MI:SS TZH:TZM')
);
