<?php
/**
 * sent_gifts tablosuna eksik kolonları ekle
 */

header('Content-Type: application/json');

require_once __DIR__ . '/Core/Database.php';

try {
    $db = \App\Core\Database::getInstance();

    $results = [];

    // Eksik kolonları ekle
    $alterQueries = [
        "ALTER TABLE sent_gifts ADD COLUMN IF NOT EXISTS gift_item_id INT UNSIGNED DEFAULT NULL AFTER id",
        "ALTER TABLE sent_gifts ADD COLUMN IF NOT EXISTS gift_type ENUM('lottie', 'gif', 'png') DEFAULT 'png' AFTER receiver_id",
        "ALTER TABLE sent_gifts ADD COLUMN IF NOT EXISTS gift_name VARCHAR(100) DEFAULT '' AFTER gift_type",
        "ALTER TABLE sent_gifts ADD COLUMN IF NOT EXISTS gift_emoji VARCHAR(20) DEFAULT '🎁' AFTER gift_name",
        "ALTER TABLE sent_gifts ADD COLUMN IF NOT EXISTS credits_sent INT UNSIGNED DEFAULT 0 AFTER gift_emoji",
        "ALTER TABLE sent_gifts ADD COLUMN IF NOT EXISTS credits_received INT UNSIGNED DEFAULT 0 AFTER credits_sent",
        "ALTER TABLE sent_gifts ADD COLUMN IF NOT EXISTS commission INT UNSIGNED DEFAULT 0 AFTER credits_received",
    ];

    foreach ($alterQueries as $query) {
        try {
            $db->query($query);
            $results[] = ['query' => substr($query, 0, 60) . '...', 'status' => 'OK ✅'];
        } catch (Exception $e) {
            // Kolon zaten varsa hata verir, devam et
            if (strpos($e->getMessage(), 'Duplicate column') !== false) {
                $results[] = ['query' => substr($query, 0, 60) . '...', 'status' => 'ZATEN VAR'];
            } else {
                $results[] = ['query' => substr($query, 0, 60) . '...', 'status' => 'HATA: ' . $e->getMessage()];
            }
        }
    }

    // Güncel kolonları göster
    $columns = $db->query("DESCRIBE sent_gifts")->fetchAll();
    $columnNames = array_column($columns, 'Field');

    echo json_encode([
        'status' => 'TABLO GÜNCELLENDİ ✅',
        'alter_results' => $results,
        'new_columns' => $columnNames,
        'has_gift_item_id' => in_array('gift_item_id', $columnNames),
        'has_gift_name' => in_array('gift_name', $columnNames),
        'message' => 'Şimdi hediye göndermeyi tekrar dene!'
    ], JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE);

} catch (Exception $e) {
    echo json_encode([
        'error' => $e->getMessage(),
        'trace' => $e->getTraceAsString()
    ], JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE);
}
