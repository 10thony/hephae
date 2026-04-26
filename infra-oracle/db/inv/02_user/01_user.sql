-- Depends on: 00_foundation, 01_lookups/03_role
CREATE TABLE inv."user" (
    user_id        RAW(16) DEFAULT SYS_GUID() PRIMARY KEY,
    username       VARCHAR2(255) NOT NULL,
    email          VARCHAR2(320) NOT NULL,
    full_name      VARCHAR2(255),
    role_id        NUMBER REFERENCES inv.role(role_id),
    password_hash  VARCHAR2(255) NOT NULL,
    is_active      NUMBER(1) DEFAULT 1 NOT NULL CHECK (is_active IN (0, 1)),
    created_at     TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP,
    updated_at     TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP,
    username_lower VARCHAR2(255) GENERATED ALWAYS AS (LOWER(username)) VIRTUAL,
    email_lower    VARCHAR2(320) GENERATED ALWAYS AS (LOWER(email)) VIRTUAL,
    CONSTRAINT uq_user_username_lower UNIQUE (username_lower),
    CONSTRAINT uq_user_email_lower UNIQUE (email_lower)
);
