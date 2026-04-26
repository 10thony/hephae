-- Depends on: 00_foundation
CREATE TABLE inv.equipment_log_type (
    log_type_id serial PRIMARY KEY,
    name        text UNIQUE NOT NULL
);
