<?php
/**
 * Create user_reports and user_blocks tables
 */

require_once __DIR__ . '/config/database.php';
require_once __DIR__ . '/Core/Database.php';

use App\Core\Database;

$db = Database::getInstance();

echo "<pre>";
echo "Creating user_reports and user_blocks tables...\n\n";

// user_reports tablosu
try {
    $db->query("
        CREATE TABLE IF NOT EXISTS user_reports (
            id INT AUTO_INCREMENT PRIMARY KEY,
            reporter_id INT NOT NULL,
            reported_id INT NOT NULL,
            reason VARCHAR(255) NOT NULL,
            status ENUM('pending', 'reviewed', 'resolved') DEFAULT 'pending',
            admin_notes TEXT NULL,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            INDEX idx_reporter (reporter_id),
            INDEX idx_reported (reported_id),
            INDEX idx_status (status),
            UNIQUE KEY unique_report (reporter_id, reported_id)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ");
    echo "✅ user_reports table created\n";
} catch (Exception $e) {
    echo "⚠️ user_reports: " . $e->getMessage() . "\n";
}

// user_blocks tablosu
try {
    $db->query("
        CREATE TABLE IF NOT EXISTS user_blocks (
            id INT AUTO_INCREMENT PRIMARY KEY,
            blocker_id INT NOT NULL,
            blocked_id INT NOT NULL,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            INDEX idx_blocker (blocker_id),
            INDEX idx_blocked (blocked_id),
            UNIQUE KEY unique_block (blocker_id, blocked_id)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ");
    echo "✅ user_blocks table created\n";
} catch (Exception $e) {
    echo "⚠️ user_blocks: " . $e->getMessage() . "\n";
}

echo "\n✅ Done!\n";
echo "</pre>";
