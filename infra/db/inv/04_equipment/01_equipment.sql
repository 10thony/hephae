-- Depends on: 00_foundation, 02_user, 01_lookups/04_equipment_status, 03_item
-- Inherits all columns from inv.item; equipment-specific columns follow.
CREATE TABLE inv.equipment (
    serial_no    text UNIQUE NOT NULL,
    model        text,
    manufacturer text,
    purchase_date date,
    warranty_exp  date,
    location     text,
    status_id    int REFERENCES inv.equipment_status,
    assigned_to  uuid REFERENCES inv."user"
) INHERITS (inv.item);

-- Required for REFERENCES inv.equipment: inherited parent PK is not used as the child's referential target.
ALTER TABLE inv.equipment
    ADD CONSTRAINT equipment_pkey PRIMARY KEY (item_id);
