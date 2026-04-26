-- Seed: inv.equipment_log
INSERT INTO inv.equipment_log (equipment_id, log_type_id, log_note, logged_by, logged_at)
SELECT e.item_id, lt.log_type_id, n.note, u.user_id, n.at::timestamptz
FROM (VALUES
    (
        'EQ-DMM-FLUKE-179',
        'Calibration',
        'Annual cal due; sent to metrology. Expected return 5 business days.',
        'jpatel',
        '2025-12-01 14:10:00+00'
    ),
    (
        'EQ-LADDER-10FT-001',
        'Inspection / PM',
        'Pre-use visual + label check; no defects noted.',
        'lchan',
        '2025-11-20 08:45:00+00'
    ),
    (
        'EQ-LTTRUCK-12',
        'Transfer / assignment',
        'Moved from site 7 to central crib; updated location in CMMS.',
        'morgan.a',
        '2025-10-02 16:30:00+00'
    )
) AS n(sku, type_name, note, user_name, at)
JOIN inv.equipment e ON e.sku = n.sku
JOIN inv.equipment_log_type lt ON lt.name = n.type_name
JOIN inv."user" u ON u.username = n.user_name;
