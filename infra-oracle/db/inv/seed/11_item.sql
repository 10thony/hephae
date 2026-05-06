-- Seed: inv.item (stock consumables; not equipment)
SET DEFINE OFF
INSERT INTO inv.item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT s.sku, s.name, s.d, c.category_id, u.unit_id, s.reorder
FROM (
    SELECT 'SKU-FST-M8-100' AS sku, 'M8 hex cap screw kit' AS name, 'Zinc, assorted lengths; bin stock' AS d, 'Consumables & fasteners' AS cat, 'Each' AS un, 24 AS reorder FROM dual UNION ALL
    SELECT 'SKU-TAPE-DUCT-BLK', 'Duct tape, black, 50mm x 30m', 'All-hands replacement stock', 'Consumables & fasteners', 'Each', 12 FROM dual UNION ALL
    SELECT 'SKU-GLV-NITR-L-CS', 'Nitrile gloves, L (case)', 'Chemical PPE, case of 10 boxes', 'PPE & safety', 'Case', 2 FROM dual
) s
JOIN inv.category c ON c.name = s.cat
JOIN inv.unit u ON u.name = s.un
WHERE NOT EXISTS (
    SELECT 1
    FROM inv.item i
    WHERE i.sku = s.sku
);
