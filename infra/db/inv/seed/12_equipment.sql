-- Seed: inv.equipment (inherits inv.item)
INSERT INTO inv.equipment (
    sku, name, description, category_id, unit_id, reorder_qty,
    serial_no, model, manufacturer, purchase_date, warranty_exp, location, status_id, assigned_to
)
SELECT
    s.sku, s.name, s.d, c.category_id, u.unit_id, s.reorder,
    s.serial, s.model, s.mfr, s.purch::date, s.warr::date, s.loc, es.status_id, usr.user_id
FROM (VALUES
    (
        'EQ-LADDER-10FT-001',
        '10 ft fibreglass stepladder',
        'Type IA, 300 lb rating; facility pool',
        'Ladders & access',
        'Each',
        0,
        'LDG-10FG-2021-00042',
        'F7100-10',
        'Louisville Ladder',
        '2021-04-12',
        '2026-04-12',
        'Warehouse A - rack B2',
        'In service',
        'lchan'
    ),
    (
        'EQ-DMM-FLUKE-179',
        'Fluke 179 true RMS multimeter',
        'Calibrated; issued to field kit',
        'Electrical & lighting',
        'Each',
        0,
        'FLK-179-7XQR18',
        '179',
        'Fluke',
        '2023-08-01',
        '2025-12-15',
        'Truck-02 tool locker',
        'In maintenance window',
        'druiz'
    ),
    (
        'EQ-LTTRUCK-12',
        'Bosch 18V combi drill',
        'Spare from pool; no assignee',
        'Power tools & accessories',
        'Each',
        0,
        'BSH-18V-CLM-9K1',
        'GSB 18V-50',
        'Bosch',
        '2020-11-20',
        NULL,
        'Crib inventory',
        'Available in pool',
        NULL
    )
) AS s(
    sku, name, d, cat, un, reorder,
    serial, model, mfr, purch, warr, loc, status, assign_username
)
JOIN inv.category c ON c.name = s.cat
JOIN inv.unit u ON u.name = s.un
JOIN inv.equipment_status es ON es.name = s.status
LEFT JOIN inv."user" usr ON usr.username = s.assign_username
ON CONFLICT (serial_no) DO NOTHING;
