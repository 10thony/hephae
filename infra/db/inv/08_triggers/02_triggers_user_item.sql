-- Depends on: 08_triggers/01_set_updated_at_function.sql
CREATE TRIGGER trg_user_updated
    BEFORE UPDATE ON inv."user"
    FOR EACH ROW EXECUTE FUNCTION inv.set_updated_at();

CREATE TRIGGER trg_item_updated
    BEFORE UPDATE ON inv.item
    FOR EACH ROW EXECUTE FUNCTION inv.set_updated_at();
