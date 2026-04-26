-- Seed: inv.item (stock consumables; not equipment)
INSERT INTO inv.item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT s.sku, s.name, s.d, c.category_id, u.unit_id, s.reorder
FROM (VALUES
    ('SKU-FST-M8-100', 'M8 hex cap screw kit', 'Zinc, assorted lengths; bin stock', 'Consumables & fasteners', 'Each', 24),
    ('SKU-TAPE-DUCT-BLK', 'Duct tape, black, 50mm x 30m', 'All-hands replacement stock', 'Consumables & fasteners', 'Each', 12),
    ('SKU-GLV-NITR-L-CS', 'Nitrile gloves, L (case)', 'Chemical PPE, case of 10 boxes', 'PPE & safety', 'Case', 2)
) AS s(sku, name, d, cat, un, reorder)
JOIN inv.category c ON c.name = s.cat
JOIN inv.unit u ON u.name = s.un
ON CONFLICT (sku) DO NOTHING;
