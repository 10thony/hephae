-- Seed: inv.equipment_log_type (lookup)
INSERT INTO inv.equipment_log_type (name) VALUES
    ('Inspection / PM'),
    ('Repair / corrective work'),
    ('Calibration'),
    ('Transfer / assignment'),
    ('Warranty / vendor service'),
    ('Install / decommission')
ON CONFLICT (name) DO NOTHING;
