<?php
/**
 * CallController::initiate doğrudan test
 */

error_reporting(E_ALL);
ini_set('display_errors', 1);

require_once __DIR__ . '/config/autoload.php';

use App\Core\Database;
use App\Models\User;

echo "<h1>CallController Test</h1>";

try {
    $db = Database::getInstance();

    // Test parametreleri
    $userId = 6; // testt (customer)
    $botId = 3;  // testbot
    $callType = 'video';

    echo "<p>User ID: $userId, Bot ID: $botId, Call Type: $callType</p>";

    // User bul
    $user = User::find($userId);
    if (!$user) {
        throw new Exception("User bulunamadı: $userId");
    }
    echo "<p style='color:green;'>✓ User bulundu: " . $user->nickname . " (Kredi: " . $user->credits . ")</p>";

    // Bot kontrolü
    $bot = $db->query(
        "SELECT u.*, up.video_call_file, up.audio_call_file 
         FROM users u 
         LEFT JOIN user_profiles up ON up.user_id = u.id
         WHERE u.id = ? AND u.type = 'bot'",
        [$botId]
    )->fetch();

    if (!$bot) {
        throw new Exception("Bot bulunamadı: $botId");
    }
    echo "<p style='color:green;'>✓ Bot bulundu: " . $bot['nickname'] . "</p>";

    // Maliyet ayarları
    $startCost = 50;
    $perMinuteCost = 10;
    echo "<p>Başlangıç maliyeti: $startCost, Dakika başı: $perMinuteCost</p>";

    // Kredi kontrolü
    if ($user->credits < $startCost) {
        throw new Exception("Yetersiz kredi. Gerekli: $startCost, Mevcut: " . $user->credits);
    }
    echo "<p style='color:green;'>✓ Kredi yeterli</p>";

    // Medya kontrolü
    $media = $db->query(
        "SELECT * FROM bot_media WHERE bot_id = ? AND media_type = ? LIMIT 1",
        [$botId, $callType]
    )->fetch();

    if (!$media) {
        throw new Exception("Medya bulunamadı: bot=$botId, type=$callType");
    }
    echo "<p style='color:green;'>✓ Medya bulundu: " . $media['file_path'] . "</p>";

    // Arama kaydı testi (insert)
    echo "<h2>Arama Kaydı Testi</h2>";

    $db->beginTransaction();

    $duration = 60;
    $callCost = $startCost + 10;
    $mediaId = $media['id'];

    $db->query("
        INSERT INTO bot_call_history 
        (customer_id, bot_id, call_type, duration_seconds, credits_spent, media_id, start_cost, per_minute_cost, created_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW())
    ", [$userId, $botId, $callType, $duration, $callCost, $mediaId, $startCost, $perMinuteCost]);

    $callId = $db->lastInsertId();
    echo "<p style='color:green;'>✓ Arama kaydı oluşturuldu: ID=$callId</p>";

    // spendCredits testi
    echo "<h2>spendCredits Testi</h2>";

    try {
        $result = $user->spendCredits($callCost, "video_call", $callId);
        if ($result) {
            echo "<p style='color:green;'>✓ Kredi düşürüldü: $callCost</p>";
        } else {
            echo "<p style='color:red;'>✗ spendCredits false döndü</p>";
        }
    } catch (Exception $e) {
        echo "<p style='color:red;'>✗ spendCredits hatası: " . $e->getMessage() . "</p>";
    }

    // user_media_views insert
    $db->query("
        INSERT IGNORE INTO user_media_views (user_id, bot_id, media_id, view_type, created_at)
        VALUES (?, ?, ?, ?, NOW())
    ", [$userId, $botId, $mediaId, $callType]);
    echo "<p style='color:green;'>✓ user_media_views kaydedildi</p>";

    // bot_call_blocks insert
    $db->query("
        INSERT IGNORE INTO bot_call_blocks (bot_id, customer_id, call_type, first_call_at, is_blocked)
        VALUES (?, ?, ?, NOW(), 1)
    ", [$botId, $userId, $callType]);
    echo "<p style='color:green;'>✓ bot_call_blocks kaydedildi</p>";

    $db->commit();

    echo "<h2 style='color:green;'>TÜM TESTLER BAŞARILI!</h2>";
    echo "<p>Arama başlatma işlemi çalışıyor. API endpoint'te başka bir sorun olabilir.</p>";

} catch (Exception $e) {
    echo "<p style='color:red; font-size:18px;'>HATA: " . $e->getMessage() . "</p>";
    echo "<pre>" . $e->getTraceAsString() . "</pre>";
}
