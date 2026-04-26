-- Depends on: 00_foundation, 01_lookups (category, unit)
CREATE TABLE inv.item (
    item_id      RAW(16) DEFAULT SYS_GUID() PRIMARY KEY,
    sku          VARCHAR2(128) UNIQUE NOT NULL,
    name         VARCHAR2(255) NOT NULL,
    description  CLOB,
    category_id  NUMBER REFERENCES inv.category(category_id),
    unit_id      NUMBER REFERENCES inv.unit(unit_id),
    reorder_qty  NUMBER CHECK (reorder_qty >= 0),
    created_at   TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP,
    updated_at   TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP
);
