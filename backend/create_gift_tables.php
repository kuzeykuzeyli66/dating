<?php
/**
 * Gift Transactions Tablosu Oluştur
 */
require_once __DIR__ . '/config/database.php';
require_once __DIR__ . '/Core/Database.php';

use App\Core\Database;

$db = Database::getInstance();

echo "<pre>";
echo "=== GIFT_TRANSACTIONS TABLOSU ===\n\n";

try {
    $db->query("
        CREATE TABLE IF NOT EXISTS gift_transactions (
            id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
            sender_id INT UNSIGNED NOT NULL,
            receiver_id INT UNSIGNED NOT NULL,
            gift_id INT UNSIGNED NOT NULL,
            credits_spent INT NOT NULL DEFAULT 0,
            sent_by_admin_id INT UNSIGNED NULL,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            
            INDEX idx_sender (sender_id),
            INDEX idx_receiver (receiver_id),
            INDEX idx_gift (gift_id),
            INDEX idx_created (created_at)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ");
    echo "✅ gift_transactions tablosu oluşturuldu!\n";
} catch (Exception $e) {
    if (strpos($e->getMessage(), 'already exists') !== false) {
        echo "✅ Tablo zaten mevcut\n";
    } else {
        echo "⚠️ Hata: " . $e->getMessage() . "\n";
    }
}

// Gifts tablosu var mı kontrol et
echo "\n=== GIFTS TABLOSU KONTROL ===\n";
try {
    $gifts = $db->query("SELECT COUNT(*) as c FROM gifts")->fetch();
    echo "✅ gifts tablosu mevcut, {$gifts['c']} hediye var\n";
} catch (Exception $e) {
    echo "⚠️ gifts tablosu yok, oluşturuluyor...\n";

    $db->query("
        CREATE TABLE IF NOT EXISTS gifts (
            id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
            name VARCHAR(100) NOT NULL,
            description TEXT NULL,
            icon_path VARCHAR(255) NULL,
            credit_cost INT NOT NULL DEFAULT 10,
            is_active TINYINT(1) DEFAULT 1,
            sort_order INT DEFAULT 0,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ");

    // Varsayılan hediyeler ekle
    $defaultGifts = [
        ['Gül', 'gifts/rose.png', 10],
        ['Kalp', 'gifts/heart.png', 15],
        ['Çikolata', 'gifts/chocolate.png', 20],
        ['Ayıcık', 'gifts/teddy.png', 50],
        ['Yüzük', 'gifts/ring.png', 100],
    ];

    foreach ($defaultGifts as $g) {
        $db->query("INSERT INTO gifts (name, icon_path, credit_cost) VALUES (?, ?, ?)", [$g[0], $g[1], $g[2]]);
    }
    echo "✅ gifts tablosu ve varsayılan hediyeler oluşturuldu\n";
}

echo "\n✅ TAMAMLANDI!\n";
echo "</pre>";
