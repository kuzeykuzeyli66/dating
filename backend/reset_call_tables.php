<?php
/**
 * TÜM TABLOKLARI DROP ET VE YENİDEN OLUŞTUR
 */

require_once __DIR__ . '/config/database.php';
require_once __DIR__ . '/Core/Database.php';

use App\Core\Database;

$db = Database::getInstance();
$pdo = $db->getConnection();

echo "<h1>TABLOLARI YENİDEN OLUŞTUR</h1>";

// 1. Tüm tabloları DROP et
$tables = ['bot_call_blocks', 'bot_call_history', 'user_media_views'];
foreach ($tables as $table) {
    try {
        $pdo->exec("DROP TABLE IF EXISTS `$table`");
        echo "<p style='color:orange;'>🗑 $table DROP edildi</p>";
    } catch (Exception $e) {
        echo "<p style='color:red;'>✗ $table DROP: " . $e->getMessage() . "</p>";
    }
}

// 2. bot_call_blocks (UNIQUE KEY YOK)
try {
    $pdo->exec("
        CREATE TABLE `bot_call_blocks` (
            `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
            `bot_id` int(10) UNSIGNED NOT NULL,
            `customer_id` int(10) UNSIGNED NOT NULL,
            `call_type` enum('video','audio') NOT NULL,
            `first_call_at` timestamp NULL DEFAULT current_timestamp(),
            `is_blocked` tinyint(1) DEFAULT 1,
            PRIMARY KEY (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ");
    echo "<p style='color:green;'>✓ bot_call_blocks oluşturuldu (UNIQUE KEY YOK)</p>";
} catch (Exception $e) {
    echo "<p style='color:red;'>✗ bot_call_blocks: " . $e->getMessage() . "</p>";
}

// 3. bot_call_history 
try {
    $pdo->exec("
        CREATE TABLE `bot_call_history` (
            `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
            `customer_id` int(10) UNSIGNED NOT NULL,
            `bot_id` int(10) UNSIGNED NOT NULL,
            `call_type` enum('video','audio') NOT NULL,
            `duration_seconds` int(10) UNSIGNED NOT NULL DEFAULT 0,
            `credits_spent` int(10) UNSIGNED NOT NULL DEFAULT 0,
            `media_id` int(10) UNSIGNED DEFAULT NULL,
            `start_cost` int(11) DEFAULT NULL,
            `per_minute_cost` int(11) DEFAULT NULL,
            `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
            PRIMARY KEY (`id`),
            KEY `customer_id` (`customer_id`),
            KEY `bot_id` (`bot_id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ");
    echo "<p style='color:green;'>✓ bot_call_history oluşturuldu</p>";
} catch (Exception $e) {
    echo "<p style='color:red;'>✗ bot_call_history: " . $e->getMessage() . "</p>";
}

// 4. user_media_views (UNIQUE KEY YOK)
try {
    $pdo->exec("
        CREATE TABLE `user_media_views` (
            `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
            `user_id` int(10) UNSIGNED NOT NULL,
            `bot_id` int(10) UNSIGNED NOT NULL,
            `media_id` int(10) UNSIGNED NOT NULL,
            `view_type` enum('video','audio') NOT NULL,
            `created_at` datetime DEFAULT current_timestamp(),
            PRIMARY KEY (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ");
    echo "<p style='color:green;'>✓ user_media_views oluşturuldu (UNIQUE KEY YOK)</p>";
} catch (Exception $e) {
    echo "<p style='color:red;'>✗ user_media_views: " . $e->getMessage() . "</p>";
}

// 5. credit_transactions (varsa dokunma)
try {
    $pdo->exec("
        CREATE TABLE IF NOT EXISTS `credit_transactions` (
            `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
            `user_id` int(10) UNSIGNED NOT NULL,
            `amount` int(11) NOT NULL,
            `balance_after` int(10) UNSIGNED NOT NULL,
            `type` enum('earn','spend','purchase','bonus','refund','admin_add','admin_remove') NOT NULL,
            `action` varchar(50) NOT NULL,
            `action_description` varchar(255) DEFAULT NULL,
            `reference_type` varchar(50) DEFAULT NULL,
            `reference_id` int(10) UNSIGNED DEFAULT NULL,
            `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
            `admin_id` int(10) UNSIGNED DEFAULT NULL,
            `package_id` int(10) UNSIGNED DEFAULT NULL,
            PRIMARY KEY (`id`),
            KEY `user_id` (`user_id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ");
    echo "<p style='color:green;'>✓ credit_transactions OK</p>";
} catch (Exception $e) {
    echo "<p style='color:red;'>✗ credit_transactions: " . $e->getMessage() . "</p>";
}

echo "<h2 style='color:green;'>TAMAMLANDI!</h2>";
echo "<p>Şimdi uygulamada arama butonuna bas!</p>";
