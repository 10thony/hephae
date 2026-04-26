-- Seed: inv.user
-- password_hash: bcrypt for the string "password" (Laravel test hash; dev/demo only)
INSERT INTO inv."user" (username, email, full_name, role_id, password_hash, is_active)
SELECT v.username, v.email, v.full_name, r.role_id, v.password_hash, v.is_active
FROM (
    SELECT 'morgan.a' AS username, 'morgan.aldred@hephae.local' AS email, 'Morgan Aldred' AS full_name, 1 AS role_id, '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi' AS password_hash, 1 AS is_active FROM dual UNION ALL
    SELECT 'jpatel', 'jaya.patel@hephae.local', 'Jaya Patel', 2, '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 1 FROM dual UNION ALL
    SELECT 'druiz', 'diego.ruiz@hephae.local', 'Diego Ruiz', 3, '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 1 FROM dual UNION ALL
    SELECT 'lchan', 'lina.chan@hephae.local', 'Lina Chan', 4, '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 1 FROM dual UNION ALL
    SELECT 'sro', 'read.only@hephae.local', 'Suraya Ro', 5, '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 1 FROM dual
) v
JOIN inv.role r ON r.role_id = v.role_id
WHERE NOT EXISTS (
    SELECT 1
    FROM inv."user" u
    WHERE LOWER(u.username) = LOWER(v.username)
);
