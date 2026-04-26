-- Depends on: 00_foundation
CREATE TABLE inv.equipment_status (
    status_id serial PRIMARY KEY,
    name      text UNIQUE NOT NULL
);
