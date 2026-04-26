-- Depends on: 02_user, 03_item (for trigger targets)
CREATE OR REPLACE FUNCTION inv.set_updated_at()
RETURNS trigger AS $$
BEGIN
    NEW.updated_at := now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
