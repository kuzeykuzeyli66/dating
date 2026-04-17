<?php
/**
 * Create user_highlights table and add highlight_profile setting
 */
require_once __DIR__ . '/config/database.php';
require_once __DIR__ . '/Core/Database.php';

use App\Core\Database;

$db = Database::getInstance();

echo "<pre>";
echo "=== USER HIGHLIGHTS TABLOSU OLUŞTURULUYOR ===\n\n";

try {
    // Create user_highlights table
    $db->query("
        CREATE TABLE IF NOT EXISTS user_highlights (
            id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
            user_id INT UNSIGNED NOT NULL,
            credits_spent INT NOT NULL DEFAULT 50,
            expires_at DATETIME NOT NULL,
            created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
            INDEX idx_user_id (user_id),
            INDEX idx_expires_at (expires_at)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ");
    echo "✅ user_highlights tablosu oluşturuldu\n";
} catch (Exception $e) {
    if (strpos($e->getMessage(), 'already exists') !== false) {
        echo "ℹ️ user_highlights tablosu zaten mevcut\n";
    } else {
        echo "ℹ️ user_highlights: " . $e->getMessage() . "\n";
    }
}

// Add highlight_profile setting if not exists
try {
    $existing = $db->query("SELECT * FROM system_settings WHERE setting_key = 'cost_highlight_profile'")->fetch();
    if (!$existing) {
        $db->query("
            INSERT INTO system_settings (setting_key, setting_value, label, description, category, setting_type, sort_order) 
            VALUES ('cost_highlight_profile', '50', 'Profil Öne Çıkarma', 'Profili öne çıkarma maliyeti', 'profile_costs', 'integer', 10)
        ");
        echo "✅ cost_highlight_profile setting eklendi (50 kredi)\n";
    } else {
        echo "ℹ️ cost_highlight_profile setting zaten mevcut\n";
    }
} catch (Exception $e) {
    echo "⚠️ Setting eklenirken hata: " . $e->getMessage() . "\n";
}

echo "\n✅ Tamamlandı!\n";
echo "</pre>";

