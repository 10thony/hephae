-- Depends on: 00_foundation, 01_lookups/03_role
CREATE TABLE inv."user" (
    user_id       uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    username      citext UNIQUE NOT NULL,
    email         citext UNIQUE NOT NULL,
    full_name     text,
    role_id       int REFERENCES inv.role,
    password_hash text NOT NULL,
    is_active     boolean DEFAULT true,
    created_at    timestamptz DEFAULT now(),
    updated_at    timestamptz DEFAULT now()
);
