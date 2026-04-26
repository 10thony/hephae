-- Depends on: 02_user
CREATE TABLE inv.activity_log (
    activity_id bigserial PRIMARY KEY,
    user_id     uuid REFERENCES inv."user",
    entity_type text, -- e.g. 'item', 'equipment', 'user'
    entity_id   uuid,
    action      text, -- e.g. 'create', 'update', 'delete', 'login', 'error'
    payload     jsonb,
    ip_address  inet,
    user_agent  text,
    created_at  timestamptz DEFAULT now()
);
