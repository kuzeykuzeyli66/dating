<?php
/**
 * Eksik tabloları oluştur
 */

require_once __DIR__ . '/config/database.php';
require_once __DIR__ . '/Core/Database.php';

use App\Core\Database;

$db = Database::getInstance();
$pdo = $db->getConnection();

echo "<h1>Eksik Tabloları Oluştur</h1>";

// bot_call_blocks
try {
    $pdo->exec("
        CREATE TABLE IF NOT EXISTS `bot_call_blocks` (
            `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
            `bot_id` int(10) UNSIGNED NOT NULL,
            `customer_id` int(10) UNSIGNED NOT NULL,
            `call_type` enum('video','audio') NOT NULL,
            `first_call_at` timestamp NULL DEFAULT current_timestamp(),
            `is_blocked` tinyint(1) DEFAULT 1,
            PRIMARY KEY (`id`),
            UNIQUE KEY `unique_block` (`bot_id`, `customer_id`, `call_type`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ");
    echo "<p style='color:green;'>✓ bot_call_blocks oluşturuldu/zaten var</p>";

    // Test verilerini temizle
    $pdo->exec("DELETE FROM bot_call_blocks");
    echo "<p style='color:orange;'>🗑 bot_call_blocks temizlendi</p>";

    // UNIQUE constraint'leri kaldır
    try {
        $pdo->exec("ALTER TABLE bot_call_blocks DROP INDEX unique_call");
        echo "<p style='color:green;'>✓ unique_call kaldırıldı</p>";
    } catch (Exception $e) {
    }
    try {
        $pdo->exec("ALTER TABLE bot_call_blocks DROP INDEX unique_block");
        echo "<p style='color:green;'>✓ unique_block kaldırıldı</p>";
    } catch (Exception $e) {
    }
} catch (Exception $e) {
    echo "<p style='color:red;'>✗ bot_call_blocks: " . $e->getMessage() . "</p>";
}

// bot_call_history
try {
    $pdo->exec("
        CREATE TABLE IF NOT EXISTS `bot_call_history` (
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
    echo "<p style='color:green;'>✓ bot_call_history oluşturuldu/zaten var</p>";

    // Eksik kolonları ekle
    try {
        $pdo->exec("ALTER TABLE bot_call_history ADD COLUMN media_id int(10) UNSIGNED DEFAULT NULL AFTER credits_spent");
        echo "<p style='color:green;'>✓ media_id kolonu eklendi</p>";
    } catch (Exception $e) {
        if (strpos($e->getMessage(), 'Duplicate column') !== false) {
            echo "<p style='color:blue;'>ℹ media_id kolonu zaten var</p>";
        } else {
            echo "<p style='color:orange;'>⚠ media_id: " . $e->getMessage() . "</p>";
        }
    }

    try {
        $pdo->exec("ALTER TABLE bot_call_history ADD COLUMN start_cost int(11) DEFAULT NULL AFTER media_id");
        echo "<p style='color:green;'>✓ start_cost kolonu eklendi</p>";
    } catch (Exception $e) {
        if (strpos($e->getMessage(), 'Duplicate column') !== false) {
            echo "<p style='color:blue;'>ℹ start_cost kolonu zaten var</p>";
        }
    }

    try {
        $pdo->exec("ALTER TABLE bot_call_history ADD COLUMN per_minute_cost int(11) DEFAULT NULL AFTER start_cost");
        echo "<p style='color:green;'>✓ per_minute_cost kolonu eklendi</p>";
    } catch (Exception $e) {
        if (strpos($e->getMessage(), 'Duplicate column') !== false) {
            echo "<p style='color:blue;'>ℹ per_minute_cost kolonu zaten var</p>";
        }
    }
} catch (Exception $e) {
    echo "<p style='color:red;'>✗ bot_call_history: " . $e->getMessage() . "</p>";
}

// user_media_views
try {
    $pdo->exec("
        CREATE TABLE IF NOT EXISTS `user_media_views` (
            `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
            `user_id` int(10) UNSIGNED NOT NULL,
            `bot_id` int(10) UNSIGNED NOT NULL,
            `media_id` int(10) UNSIGNED NOT NULL,
            `view_type` enum('video','audio') NOT NULL,
            `created_at` datetime DEFAULT current_timestamp(),
            PRIMARY KEY (`id`),
            UNIQUE KEY `unique_view` (`user_id`, `bot_id`, `media_id`, `view_type`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ");
    echo "<p style='color:green;'>✓ user_media_views oluşturuldu/zaten var</p>";

    // Test verilerini temizle
    $pdo->exec("DELETE FROM user_media_views");
    echo "<p style='color:orange;'>🗑 user_media_views temizlendi</p>";

    // UNIQUE constraint kaldır
    try {
        $pdo->exec("ALTER TABLE user_media_views DROP INDEX unique_view");
        echo "<p style='color:green;'>✓ unique_view kaldırıldı</p>";
    } catch (Exception $e) {
    }
    try {
        $pdo->exec("ALTER TABLE user_media_views DROP INDEX unique_call");
        echo "<p style='color:green;'>✓ unique_call kaldırıldı</p>";
    } catch (Exception $e) {
    }
} catch (Exception $e) {
    echo "<p style='color:red;'>✗ user_media_views: " . $e->getMessage() . "</p>";
}

// credit_transactions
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
    echo "<p style='color:green;'>✓ credit_transactions oluşturuldu/zaten var</p>";
} catch (Exception $e) {
    echo "<p style='color:red;'>✗ credit_transactions: " . $e->getMessage() . "</p>";
}

echo "<h2>TAMAMLANDI!</h2>";

// error_logs tablosu
try {
    $pdo->exec("
        CREATE TABLE IF NOT EXISTS `error_logs` (
            `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT,
            `level` varchar(20) NOT NULL,
            `message` text NOT NULL,
            `context` text DEFAULT NULL,
            `file` varchar(255) DEFAULT NULL,
            `line` int(10) UNSIGNED DEFAULT NULL,
            `trace` text DEFAULT NULL,
            `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
            PRIMARY KEY (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ");
    echo "<p style='color:green;'>✓ error_logs oluşturuldu/zaten var</p>";
} catch (Exception $e) {
    echo "<p style='color:red;'>✗ error_logs: " . $e->getMessage() . "</p>";
}

// Son hataları göster
echo "<h2>Son API Hataları:</h2>";
try {
    $errors = $db->query("SELECT * FROM error_logs ORDER BY created_at DESC LIMIT 5")->fetchAll();
    if (empty($errors)) {
        echo "<p>Hata kaydı yok.</p>";
    } else {
        foreach ($errors as $err) {
            echo "<div style='background:#ffeeee; padding:10px; margin:5px 0; border-left:4px solid red;'>";
            echo "<strong>" . $err['level'] . "</strong> - " . date('Y-m-d H:i:s', strtotime($err['created_at'])) . "<br>";
            echo "<code>" . htmlspecialchars($err['message']) . "</code><br>";
            echo "<small>File: " . $err['file'] . " Line: " . $err['line'] . "</small>";
            echo "</div>";
        }
    }
} catch (Exception $e) {
    echo "<p style='color:red;'>Hata logları okunamadı: " . $e->getMessage() . "</p>";
}

echo "<p>Şimdi uygulamada arama butonuna tekrar bas.</p>";

