-- Seed: inv.category (lookup)
INSERT INTO inv.category (name) VALUES
    ('Hand tools'),
    ('Power tools & accessories'),
    ('PPE & safety'),
    ('Electrical & lighting'),
    ('HVAC & mechanical'),
    ('IT & AV hardware'),
    ('Ladders & access'),
    ('Consumables & fasteners')
ON CONFLICT (name) DO NOTHING;
