-- Seed: inv.item (additional consumables and small stock; not equipment)
INSERT INTO inv.item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT s.sku, s.name, s.d, c.category_id, u.unit_id, s.reorder
FROM (VALUES
    ('SKU-PPE-GLS-CLEAR-CS', 'Safety glasses, clear, case', 'ANSI Z87+; 12 pair per case', 'PPE & safety', 'Case', 3),
    ('SKU-PPE-EAR-FOAM-200', 'Disposable ear plugs, corded, box/200', 'NRR 32 dB; high-noise work areas', 'PPE & safety', 'Box', 2),
    ('SKU-EL-WNUT-ASSY-1', 'Wire nut assortment, 22-10 AWG', 'Jug mix; panel and lighting stock', 'Electrical & lighting', 'Box', 4),
    ('SKU-CNS-ZIPT-8IN-BLK', 'Cable zip ties, 8 in, UV black, bag/500', 'Rack and tray bundling', 'Consumables & fasteners', 'Box', 6),
    ('SKU-CNS-SHOP-TOWEL-CS', 'Shop towels, blue, case', 'Spill and wipe-down; maintenance crib', 'Consumables & fasteners', 'Case', 2),
    ('SKU-HVAC-FILTER-20x25x1', 'Pleated air filter 20x25x1, MERV 11', 'RTU and office RT replacement set', 'HVAC & mechanical', 'Each', 8),
    ('SKU-IT-USBC-2M-10', 'USB-C to USB-C cable, 2 m, 10 pack', 'Laptop dock and test bench', 'IT & AV hardware', 'Box', 2),
    ('SKU-IT-CAT6-KEY-50', 'Cat6 keystone jack, UTP, box/50', 'IDF punch-down spares', 'IT & AV hardware', 'Box', 1),
    ('SKU-HT-DRILL-BIT-29', 'HSS drill index, 1/16-1/2 in, 29 pc', 'Job case for millwright bench', 'Hand tools', 'Each', 1),
    ('SKU-HT-MEAS-TAPE-25', 'Magnetic tape measure, 25 ft', 'Carpenter trade stock', 'Hand tools', 'Each', 4),
    ('SKU-CNS-ROPE-CAULK-1', 'Rope caulk, non-hardening, 90 ft', 'Conduit and panel seals', 'Consumables & fasteners', 'Each', 3),
    ('SKU-EL-CONTACT-SPRAY-2', 'Electrical contact cleaner, 14 oz, case/12', 'Switchgear and control cleaning', 'Electrical & lighting', 'Case', 1)
) AS s(sku, name, d, cat, un, reorder)
JOIN inv.category c ON c.name = s.cat
JOIN inv.unit u ON u.name = s.un
ON CONFLICT (sku) DO NOTHING;
