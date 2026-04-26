-- Depends on: 02_user, 01_lookups/05_equipment_log_type, 04_equipment
CREATE TABLE inv.equipment_log (
    log_id      bigserial PRIMARY KEY,
    equipment_id uuid REFERENCES inv.equipment,
    log_type_id  int REFERENCES inv.equipment_log_type,
    log_note     text,
    logged_by   uuid REFERENCES inv."user",
    logged_at   timestamptz DEFAULT now()
);
