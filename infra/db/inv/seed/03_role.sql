-- Seed: inv.role (lookup)
INSERT INTO inv.role (name) VALUES
    ('System administrator'),
    ('Inventory manager'),
    ('Warehouse lead'),
    ('Field technician'),
    ('Auditor (read-only)'),
    ('Service desk')
ON CONFLICT (name) DO NOTHING;
