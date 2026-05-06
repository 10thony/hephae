-- Seed: inv.equipment (specialized / capital assets; inherits inv.item)
SET DEFINE OFF
INSERT INTO inv.equipment (
    sku, name, description, category_id, unit_id, reorder_qty,
    serial_no, model, manufacturer, purchase_date, warranty_exp, location, status_id, assigned_to
)
SELECT
    s.sku, s.name, s.d, c.category_id, u.unit_id, s.reorder,
    s.serial, s.model, s.mfr, TO_DATE(s.purch, 'YYYY-MM-DD'), TO_DATE(s.warr, 'YYYY-MM-DD'), s.loc, es.status_id, usr.user_id
FROM (
    SELECT 'EQ-OTDR-AFL-N3900' AS sku, 'AFL N3900 OTDR w/ VFL' AS name, 'Singlemode test set; long-haul acceptance' AS d, 'IT & AV hardware' AS cat, 'Each' AS un, 0 AS reorder, 'AFL-OTDR-N39-7K2M' AS serial, 'N3900' AS model, 'AFL' AS mfr, '2022-03-15' AS purch, '2025-03-15' AS warr, 'Network lab bench 3' AS loc, 'In service' AS status, 'jpatel' AS assign_username FROM dual UNION ALL
    SELECT 'EQ-THERM-FLK-TI480', 'Fluke Ti480 PRO IR camera', '640x480; electrical thermography', 'Electrical & lighting', 'Each', 0, 'FLK-TI480-9A1B', 'Ti480 PRO', 'Fluke', '2021-09-01', '2024-09-01', 'Electrical shop - locked cage', 'In service', 'druiz' FROM dual UNION ALL
    SELECT 'EQ-CRIMP-PAN-EPZ', 'Panduit Crimpall 8000 press', 'Modular and coax dies; data team', 'IT & AV hardware', 'Each', 0, 'PND-CP8000-3L9X', 'Crimpall 8000', 'Panduit', '2019-07-20', NULL, 'IDF-2 tool cabinet', 'In maintenance window', 'jpatel' FROM dual UNION ALL
    SELECT 'EQ-BORSCP-IP-DEW', 'DeWalt 20V max inspection camera', '9mm probe; 3 m cable', 'HVAC & mechanical', 'Each', 0, 'DW-INSPECT-2P8Q', 'DCT410S1', 'DeWalt', '2023-01-10', '2026-01-10', 'HVAC van 1 lockbox', 'In service', 'lchan' FROM dual UNION ALL
    SELECT 'EQ-LOTO-KIT-MASTER-24', 'Master Lock portable group lockout kit', 'Hasps, tags, 24 positions', 'PPE & safety', 'Each', 0, 'MST-LOTO-S1486VF', '1486VF', 'Master Lock', '2020-05-04', NULL, 'Central LOTO cabinet', 'Available in pool', NULL FROM dual UNION ALL
    SELECT 'EQ-MEGGER-MIT-1555', 'Megger MIT1555 5kV insulation tester', 'Substation and motor rounds', 'Electrical & lighting', 'Each', 0, 'MGR-MIT15-1R7N', 'MIT1555', 'Megger', '2018-11-30', NULL, 'Substation outbuilding C', 'In service', 'druiz' FROM dual UNION ALL
    SELECT 'EQ-TRUCK-FLT-RT40', 'Raymond reach truck 4000 lb', 'Asset tag; narrow aisle A', 'HVAC & mechanical', 'Each', 0, 'RMD-RT40-2019-14', 'RT40-AC', 'Raymond', '2019-04-18', '2024-12-01', 'Narrow aisle A - charge bay', 'Out for repair', NULL FROM dual UNION ALL
    SELECT 'EQ-EXH-FAN-PORT-8K', 'Big Ass Fans Yellow Jacket portable, 8 ft', 'Event and outage cooling', 'HVAC & mechanical', 'Each', 0, 'BAF-YJ-8-6T3Q', 'YJ-8-01', 'Big Ass Fans', '2017-08-22', NULL, 'Warehouse mezzanine staging', 'Quarantined / hold', 'morgan.a' FROM dual UNION ALL
    SELECT 'EQ-UPS-APC-SURT2K', 'APC Smart-UPS SRT 2000 w/ NMC', 'Rack 12 - production stack', 'IT & AV hardware', 'Each', 0, 'APC-SURT2K-9D4K2', 'SURT2000XLI', 'APC by Schneider', '2024-02-14', '2027-02-14', 'Data hall rack 12', 'In service', 'jpatel' FROM dual UNION ALL
    SELECT 'EQ-PDT-LIFTPR-2T', 'Lift-Plus 2T aluminum racing jack', 'Pit and shop vehicle ops', 'HVAC & mechanical', 'Each', 0, 'LFP-2T-2018-09', 'LP-2.0-ALU', 'Lift-Plus (demo brand)', '2018-10-11', NULL, 'Auto shop - pit lane', 'In service', 'lchan' FROM dual UNION ALL
    SELECT 'EQ-LCR-HIOKI-3511', 'Hioki LCR meter, 1 MHz', 'Winding and cap QA', 'Electrical & lighting', 'Each', 0, 'HIO-3511-0M8C', 'IM3523A', 'Hioki', '2020-12-01', '2023-12-01', 'Metrology room shelf B', 'In maintenance window', 'jpatel' FROM dual UNION ALL
    SELECT 'EQ-TRMS-KLE-600A', 'Klein clamp meter 600A AC/DC, TRMS', 'HVAC electrical checks', 'HVAC & mechanical', 'Each', 0, 'KLN-CL800-4R2B', 'CL800', 'Klein Tools', '2022-06-07', '2025-06-07', 'HVAC van 2 bag', 'In service', 'druiz' FROM dual UNION ALL
    SELECT 'EQ-RTK-TOP-RS2', 'Topcon HiPer RS2 GNSS rover', 'Asset survey; RTK base pairing', 'Ladders & access', 'Each', 0, 'TPC-RS2-2020-11', 'HiPer RS2', 'Topcon', '2020-11-19', '2023-11-19', 'Site survey hard case 7', 'Available in pool', NULL FROM dual UNION ALL
    SELECT 'EQ-GAF-LIF-MSA', 'MSA SRL 30 ft, self-retracting lifeline', 'Rooftop fall protection kit', 'Ladders & access', 'Each', 0, 'MSA-EVR30-1K3P', 'V-SERIES SRL', 'MSA', '2021-01-25', '2026-01-25', 'Safety trailer green bin', 'In service', 'lchan' FROM dual UNION ALL
    SELECT 'EQ-PW-MIL-2767', 'Milwaukee M18 FUEL 1/2 in high torque impact', 'Torque for heavy bolting', 'Power tools & accessories', 'Each', 0, 'MIL-2767-20-8B4Q', '2767-20', 'Milwaukee', '2019-09-09', '2022-09-09', 'Field kit orange pelican', 'In service', 'druiz' FROM dual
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
