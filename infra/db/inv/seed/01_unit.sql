-- Seed: inv.unit (lookup)
-- Conventional UOMs for MRO and facility inventory
INSERT INTO inv.unit (name) VALUES
    ('Each'),
    ('Box'),
    ('Case'),
    ('Pallet'),
    ('Liter'),
    ('Kilogram')
ON CONFLICT (name) DO NOTHING;
