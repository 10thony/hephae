-- Depends on: 02_user, 03_item (for trigger targets)
CREATE OR REPLACE TRIGGER inv.trg_user_set_updated_at
    BEFORE UPDATE ON inv."user"
    FOR EACH ROW
BEGIN
    :NEW.updated_at := SYSTIMESTAMP;
END;
/

CREATE OR REPLACE TRIGGER inv.trg_item_set_updated_at
    BEFORE UPDATE ON inv.item
    FOR EACH ROW
BEGIN
    :NEW.updated_at := SYSTIMESTAMP;
END;
/

CREATE OR REPLACE TRIGGER inv.trg_equipment_set_updated_at
    BEFORE UPDATE ON inv.equipment
    FOR EACH ROW
BEGIN
    :NEW.updated_at := SYSTIMESTAMP;
END;
/
