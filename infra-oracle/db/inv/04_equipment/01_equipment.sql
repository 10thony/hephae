-- Depends on: 00_foundation, 02_user, 01_lookups/04_equipment_status, 03_item
-- Oracle does not support table inheritance, so equipment duplicates the base item columns.
CREATE TABLE inv.equipment (
    item_id       RAW(16) DEFAULT SYS_GUID() PRIMARY KEY,
    sku           VARCHAR2(128) UNIQUE NOT NULL,
    name          VARCHAR2(255) NOT NULL,
    description   CLOB,
    category_id   NUMBER REFERENCES inv.category(category_id),
    unit_id       NUMBER REFERENCES inv.unit(unit_id),
    reorder_qty   NUMBER CHECK (reorder_qty >= 0),
    created_at    TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP,
    updated_at    TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP,
    serial_no     VARCHAR2(255) UNIQUE NOT NULL,
    model         VARCHAR2(255),
    manufacturer  VARCHAR2(255),
    purchase_date date,
    warranty_exp  date,
    location      VARCHAR2(255),
    status_id     NUMBER REFERENCES inv.equipment_status(status_id),
    assigned_to   RAW(16) REFERENCES inv."user"(user_id)
);
