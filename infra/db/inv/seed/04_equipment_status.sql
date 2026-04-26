-- Seed: inv.equipment_status (lookup)
INSERT INTO inv.equipment_status (name) VALUES
    ('In service'),
    ('Available in pool'),
    ('Out for repair'),
    ('In maintenance window'),
    ('Quarantined / hold'),
    ('Retired / disposed')
ON CONFLICT (name) DO NOTHING;
