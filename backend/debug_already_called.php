<?php
/**
 * Debug: Already Called Feature Test
 */
require_once __DIR__ . '/bootstrap.php';

use App\Core\Database;

$db = Database::getInstance();

echo "<h1>Debug: Already Called Feature</h1>";

// 1. bot_call_blocks tablosunu kontrol et
echo "<h2>1. bot_call_blocks Tablosu</h2>";
try {
    $blocks = $db->query("SELECT * FROM bot_call_blocks ORDER BY id DESC LIMIT 20")->fetchAll();
    echo "<p>Toplam kayıt: " . count($blocks) . "</p>";
    if (count($blocks) > 0) {
        echo "<table border='1'><tr><th>ID</th><th>Bot ID</th><th>Customer ID</th><th>Call Type</th><th>First Call At</th><th>Is Blocked</th></tr>";
        foreach ($blocks as $block) {
            echo "<tr>";
            echo "<td>{$block['id']}</td>";
            echo "<td>{$block['bot_id']}</td>";
            echo "<td>{$block['customer_id']}</td>";
            echo "<td>{$block['call_type']}</td>";
            echo "<td>{$block['first_call_at']}</td>";
            echo "<td>{$block['is_blocked']}</td>";
            echo "</tr>";
        }
        echo "</table>";
    } else {
        echo "<p style='color:red;'>TABLO BOŞ! Hiç arama kaydı yok.</p>";
    }
} catch (Exception $e) {
    echo "<p style='color:red;'>HATA: " . $e->getMessage() . "</p>";
}

// 2. Test: Belirli bir müşteri ve bot için kontrol
echo "<h2>2. API Response Simülasyonu</h2>";

// Test için ilk müşteriyi bul
$customer = $db->query("SELECT id, nickname FROM users WHERE type = 'customer' LIMIT 1")->fetch();
if ($customer) {
    echo "<p>Test Müşteri: ID={$customer['id']}, Nickname={$customer['nickname']}</p>";

    // Test için ilk botu bul
    $bot = $db->query("SELECT u.id, u.nickname FROM users u WHERE u.type = 'bot' LIMIT 1")->fetch();
    if ($bot) {
        echo "<p>Test Bot: ID={$bot['id']}, Nickname={$bot['nickname']}</p>";

        // Already called kontrol
        $videoBlock = $db->query(
            "SELECT id FROM bot_call_blocks WHERE bot_id = ? AND customer_id = ? AND call_type = 'video'",
            [$bot['id'], $customer['id']]
        )->fetch();
        $audioBlock = $db->query(
            "SELECT id FROM bot_call_blocks WHERE bot_id = ? AND customer_id = ? AND call_type = 'audio'",
            [$bot['id'], $customer['id']]
        )->fetch();

        echo "<p><strong>already_called_video:</strong> " . ($videoBlock !== false ? 'TRUE' : 'FALSE') . "</p>";
        echo "<p><strong>already_called_audio:</strong> " . ($audioBlock !== false ? 'TRUE' : 'FALSE') . "</p>";
    }
}

// 3. Bot media kontrol
echo "<h2>3. Bot Media (Arama Dosyaları)</h2>";
$media = $db->query("SELECT bot_id, media_type, COUNT(*) as count FROM bot_media GROUP BY bot_id, media_type ORDER BY bot_id")->fetchAll();
echo "<table border='1'><tr><th>Bot ID</th><th>Media Type</th><th>Count</th></tr>";
foreach ($media as $m) {
    echo "<tr><td>{$m['bot_id']}</td><td>{$m['media_type']}</td><td>{$m['count']}</td></tr>";
}
echo "</table>";

echo "<h2>4. Sonuç</h2>";
echo "<p>Eğer bot_call_blocks tablosu boş ise, daha önce yapılan aramalar kaydedilmemiştir.</p>";
echo "<p>CallController.php içinde INSERT IGNORE INTO bot_call_blocks ... olmalı.</p>";
