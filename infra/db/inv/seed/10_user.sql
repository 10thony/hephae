-- Seed: inv.user
-- password_hash: bcrypt for the string "password" (Laravel test hash; dev/demo only)
INSERT INTO inv."user" (username, email, full_name, role_id, password_hash, is_active)
SELECT v.username, v.email::citext, v.full_name, r.role_id, v.password_hash, v.is_active
FROM (VALUES
    ('morgan.a', 'morgan.aldred@hephae.local', 'Morgan Aldred', 1, '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', true),
    ('jpatel', 'jaya.patel@hephae.local', 'Jaya Patel', 2, '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', true),
    ('druiz', 'diego.ruiz@hephae.local', 'Diego Ruiz', 3, '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', true),
    ('lchan', 'lina.chan@hephae.local', 'Lina Chan', 4, '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', true),
    ('sro', 'read.only@hephae.local', 'Suraya Ro', 5, '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', true)
) AS v(username, email, full_name, role_id, password_hash, is_active)
JOIN inv.role r ON r.role_id = v.role_id
ON CONFLICT (username) DO NOTHING;
