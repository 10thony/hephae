-- Seed: inv.activity_log
INSERT INTO inv.activity_log (user_id, entity_type, entity_id, action, payload, ip_address, user_agent, created_at)
SELECT u.user_id, a.entity_type, a.entity_id, a.action, a.payload, a.ip, a.ua, TO_TIMESTAMP_TZ(a.at, 'YYYY-MM-DD HH24:MI:SS TZH:TZM')
FROM (
    SELECT
        'jpatel' AS username,
        'item' AS entity_type,
        (SELECT MIN(item_id) FROM inv.item WHERE sku = 'SKU-FST-M8-100') AS entity_id,
        'create' AS action,
        '{"sku": "SKU-FST-M8-100", "source": "import"}' AS payload,
        '10.0.4.12' AS ip,
        'Hephae-Client/0.1' AS ua,
        '2025-09-15 10:00:00 +00:00' AS at
    FROM dual UNION ALL
    SELECT
        'druiz',
        'equipment',
        (SELECT MIN(item_id) FROM inv.equipment WHERE sku = 'EQ-DMM-FLUKE-179'),
        'update',
        '{"fields": ["location", "status_id"]}',
        '192.168.33.8',
        'Hephae-Client/0.1',
        '2025-12-01 15:22:00 +00:00'
    FROM dual UNION ALL
    SELECT
        'morgan.a',
        'user',
        (SELECT MIN(user_id) FROM inv."user" WHERE LOWER(username) = 'morgan.a'),
        'login',
        '{}',
        '10.0.0.1',
        'Hephae-Client/0.1',
        '2025-12-10 09:01:00 +00:00'
    FROM dual
) a
JOIN inv."user" u ON LOWER(u.username) = LOWER(a.username)
WHERE NOT EXISTS (
    SELECT 1
    FROM inv.activity_log al
    WHERE al.user_id = u.user_id
      AND al.entity_type = a.entity_type
      AND NVL(al.action, 'x') = NVL(a.action, 'x')
      AND al.created_at = TO_TIMESTAMP_TZ(a.at, 'YYYY-MM-DD HH24:MI:SS TZH:TZM')
);
