-- Seed: inv.item (additional consumables and small stock; not equipment)
SET DEFINE OFF
INSERT INTO inv.item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT s.sku, s.name, s.d, c.category_id, u.unit_id, s.reorder
FROM (
    SELECT 'SKU-PPE-GLS-CLEAR-CS' AS sku, 'Safety glasses, clear, case' AS name, 'ANSI Z87+; 12 pair per case' AS d, 'PPE & safety' AS cat, 'Case' AS un, 3 AS reorder FROM dual UNION ALL
    SELECT 'SKU-PPE-EAR-FOAM-200', 'Disposable ear plugs, corded, box/200', 'NRR 32 dB; high-noise work areas', 'PPE & safety', 'Box', 2 FROM dual UNION ALL
    SELECT 'SKU-EL-WNUT-ASSY-1', 'Wire nut assortment, 22-10 AWG', 'Jug mix; panel and lighting stock', 'Electrical & lighting', 'Box', 4 FROM dual UNION ALL
    SELECT 'SKU-CNS-ZIPT-8IN-BLK', 'Cable zip ties, 8 in, UV black, bag/500', 'Rack and tray bundling', 'Consumables & fasteners', 'Box', 6 FROM dual UNION ALL
    SELECT 'SKU-CNS-SHOP-TOWEL-CS', 'Shop towels, blue, case', 'Spill and wipe-down; maintenance crib', 'Consumables & fasteners', 'Case', 2 FROM dual UNION ALL
    SELECT 'SKU-HVAC-FILTER-20x25x1', 'Pleated air filter 20x25x1, MERV 11', 'RTU and office RT replacement set', 'HVAC & mechanical', 'Each', 8 FROM dual UNION ALL
    SELECT 'SKU-IT-USBC-2M-10', 'USB-C to USB-C cable, 2 m, 10 pack', 'Laptop dock and test bench', 'IT & AV hardware', 'Box', 2 FROM dual UNION ALL
    SELECT 'SKU-IT-CAT6-KEY-50', 'Cat6 keystone jack, UTP, box/50', 'IDF punch-down spares', 'IT & AV hardware', 'Box', 1 FROM dual UNION ALL
    SELECT 'SKU-HT-DRILL-BIT-29', 'HSS drill index, 1/16-1/2 in, 29 pc', 'Job case for millwright bench', 'Hand tools', 'Each', 1 FROM dual UNION ALL
    SELECT 'SKU-HT-MEAS-TAPE-25', 'Magnetic tape measure, 25 ft', 'Carpenter trade stock', 'Hand tools', 'Each', 4 FROM dual UNION ALL
    SELECT 'SKU-CNS-ROPE-CAULK-1', 'Rope caulk, non-hardening, 90 ft', 'Conduit and panel seals', 'Consumables & fasteners', 'Each', 3 FROM dual UNION ALL
    SELECT 'SKU-EL-CONTACT-SPRAY-2', 'Electrical contact cleaner, 14 oz, case/12', 'Switchgear and control cleaning', 'Electrical & lighting', 'Case', 1 FROM dual
) s
JOIN inv.category c ON c.name = s.cat
JOIN inv.unit u ON u.name = s.un
WHERE NOT EXISTS (
    SELECT 1
    FROM inv.item i
    WHERE i.sku = s.sku
);
