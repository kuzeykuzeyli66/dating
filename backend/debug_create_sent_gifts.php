<?php
/**
 * DEBUG - sent_gifts tablosunu kontrol et ve oluştur
 */

header('Content-Type: application/json');

require_once __DIR__ . '/Core/Database.php';

try {
    $db = \App\Core\Database::getInstance();

    // 1. sent_gifts tablosu var mı?
    $tableExists = $db->query("SHOW TABLES LIKE 'sent_gifts'")->fetch();

    if (!$tableExists) {
        // Tablo yok - oluştur!
        $db->query("
            CREATE TABLE sent_gifts (
                id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
                gift_item_id INT UNSIGNED DEFAULT NULL,
                sender_id INT UNSIGNED NOT NULL,
                receiver_id INT UNSIGNED NOT NULL,
                gift_type ENUM('lottie', 'gif', 'png') DEFAULT 'png',
                gift_name VARCHAR(100) NOT NULL,
                gift_emoji VARCHAR(20) DEFAULT '🎁',
                credits_sent INT UNSIGNED NOT NULL DEFAULT 0,
                credits_received INT UNSIGNED NOT NULL DEFAULT 0,
                commission INT UNSIGNED NOT NULL DEFAULT 0,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                INDEX idx_sender (sender_id),
                INDEX idx_receiver (receiver_id)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
        ");

        echo json_encode([
            'status' => 'TABLO OLUŞTURULDU ✅',
            'table_name' => 'sent_gifts',
            'message' => 'Tablo başarıyla oluşturuldu! Şimdi hediye göndermeyi tekrar dene.'
        ], JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE);
    } else {
        // Tablo var - kolonları kontrol et
        $columns = $db->query("DESCRIBE sent_gifts")->fetchAll();
        $columnNames = array_column($columns, 'Field');

        echo json_encode([
            'status' => 'TABLO MEVCUT ✅',
            'table_name' => 'sent_gifts',
            'columns' => $columnNames,
            'has_gift_item_id' => in_array('gift_item_id', $columnNames),
            'message' => 'Tablo zaten mevcut. Kolonlar yukarıda.'
        ], JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE);
    }

} catch (Exception $e) {
    echo json_encode([
        'error' => $e->getMessage(),
        'trace' => $e->getTraceAsString()
    ], JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE);
}
