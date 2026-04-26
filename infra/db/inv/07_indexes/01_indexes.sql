-- Depends on: all prior table scripts
CREATE INDEX idx_item_category      ON inv.item(category_id);
CREATE INDEX idx_item_sku          ON inv.item(sku);
CREATE INDEX idx_equipment_sn      ON inv.equipment(serial_no);
CREATE INDEX idx_equipment_status  ON inv.equipment(status_id);
CREATE INDEX idx_equipment_assigned ON inv.equipment(assigned_to);
CREATE INDEX idx_equipment_log_eq   ON inv.equipment_log(equipment_id);
CREATE INDEX idx_activity_user     ON inv.activity_log(user_id);
CREATE INDEX idx_activity_entity   ON inv.activity_log(entity_type, entity_id);
CREATE INDEX idx_activity_created  ON inv.activity_log(created_at);
