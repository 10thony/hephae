-- Depends on: 00_foundation
CREATE TABLE inv.role (
    role_id serial PRIMARY KEY,
    name    text UNIQUE NOT NULL
);
