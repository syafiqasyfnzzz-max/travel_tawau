<?php
// ONE-TIME ADMIN SEEDER — delete this file after running!
require_once __DIR__ . '/backend/config/config.php';
require_once __DIR__ . '/backend/config/Database.php';

try {
    $db = Database::getInstance();
    $pdo = $db->getConnection();

    $adminHash = password_hash('admin123', PASSWORD_BCRYPT);
    $touristHash = password_hash('test123', PASSWORD_BCRYPT);

    $pdo->prepare("
        INSERT INTO users (email, password, full_name, role, is_active)
        VALUES (?, ?, 'Admin Tawau', 'admin', 1)
        ON DUPLICATE KEY UPDATE password=VALUES(password), role='admin', is_active=1
    ")->execute(['admin@tawau.com', $adminHash]);

    $pdo->prepare("
        INSERT INTO users (email, password, full_name, role, is_active)
        VALUES (?, ?, 'Test User', 'tourist', 1)
        ON DUPLICATE KEY UPDATE password=VALUES(password), is_active=1
    ")->execute(['user@tawau.com', $touristHash]);

    $rows = $pdo->query("SELECT user_id, email, role, is_active FROM users")->fetchAll(PDO::FETCH_ASSOC);
    echo "<h2 style='color:green'>✅ Done!</h2><pre>";
    print_r($rows);
    echo "</pre><p style='color:red'><strong>DELETE this file now: /TravelTawau/seed_admin.php</strong></p>";
} catch (Exception $e) {
    echo "<h2 style='color:red'>❌ Error</h2><pre>" . $e->getMessage() . "</pre>";
}
