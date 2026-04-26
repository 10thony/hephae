-- Depends on: 00_foundation
CREATE TABLE inv.category (
    category_id serial PRIMARY KEY,
    name        text UNIQUE NOT NULL
);
