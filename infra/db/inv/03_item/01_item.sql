-- Depends on: 00_foundation, 01_lookups (category, unit)
CREATE TABLE inv.item (
    item_id     uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    sku         text UNIQUE NOT NULL,
    name        text NOT NULL,
    description text,
    category_id int REFERENCES inv.category,
    unit_id     int REFERENCES inv.unit,
    reorder_qty int CHECK (reorder_qty >= 0),
    created_at  timestamptz DEFAULT now(),
    updated_at  timestamptz DEFAULT now()
);
