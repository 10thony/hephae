-- Depends on: 00_foundation
CREATE TABLE inv.unit (
    unit_id serial PRIMARY KEY,
    name    text UNIQUE NOT NULL
);
