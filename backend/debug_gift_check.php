<?php
/**
 * DEBUG - Sunucudaki GiftController durumunu kontrol et
 */

header('Content-Type: application/json');

$giftControllerPath = __DIR__ . '/Controllers/Api/V1/GiftController.php';

if (!file_exists($giftControllerPath)) {
    echo json_encode(['error' => 'GiftController.php bulunamadı!']);
    exit;
}

$content = file_get_contents($giftControllerPath);

// sent_gifts tablosuna yazıyor mu kontrol et
$usesSentGifts = strpos($content, 'sent_gifts') !== false;
$usesGiftsTable = strpos($content, "INSERT INTO gifts") !== false;

echo json_encode([
    'file_exists' => true,
    'file_size' => filesize($giftControllerPath),
    'last_modified' => date('Y-m-d H:i:s', filemtime($giftControllerPath)),
    'uses_sent_gifts_table' => $usesSentGifts,
    'uses_old_gifts_insert' => $usesGiftsTable,
    'status' => $usesSentGifts ? 'GÜNCEL ✅' : 'ESKİ ❌ - Dosyayı sunucuya yükle!',

    // sent_gifts tablosu var mı kontrol et
    'sql_check' => "SHOW TABLES LIKE 'sent_gifts' -- Bu SQL'i phpMyAdmin'de çalıştır",
], JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE);
