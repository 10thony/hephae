-- Seed: inv.activity_log
INSERT INTO inv.activity_log (user_id, entity_type, entity_id, action, payload, ip_address, user_agent, created_at)
SELECT u.user_id, a.entity_type, a.entity_id, a.action, a.payload::jsonb, a.ip::inet, a.ua, a.at::timestamptz
FROM (VALUES
    (
        'jpatel',
        'item',
        (SELECT item_id FROM inv.item WHERE sku = 'SKU-FST-M8-100' LIMIT 1),
        'create',
        '{"sku": "SKU-FST-M8-100", "source": "import"}',
        '10.0.4.12',
        'Hephae-Client/0.1',
        '2025-09-15 10:00:00+00'
    ),
    (
        'druiz',
        'equipment',
        (SELECT item_id FROM inv.equipment WHERE sku = 'EQ-DMM-FLUKE-179' LIMIT 1),
        'update',
        '{"fields": ["location", "status_id"]}',
        '192.168.33.8',
        'Hephae-Client/0.1',
        '2025-12-01 15:22:00+00'
    ),
    (
        'morgan.a',
        'user',
        (SELECT user_id FROM inv."user" WHERE username = 'morgan.a' LIMIT 1),
        'login',
        '{}',
        '10.0.0.1',
        'Hephae-Client/0.1',
        '2025-12-10 09:01:00+00'
    )
) AS a(username, entity_type, entity_id, action, payload, ip, ua, at)
JOIN inv."user" u ON u.username = a.username;
