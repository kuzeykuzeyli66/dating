<?php
/**
 * Test kullanıcısına kredi ver ve database tabloları kontrol et
 */

require_once __DIR__ . '/config/database.php';
require_once __DIR__ . '/Core/Database.php';

use App\Core\Database;

$db = Database::getInstance();

// User ID 6'ya (testt) kredi ver
$userId = 6;
$newCredits = 1000;

$db->query("UPDATE users SET credits = ? WHERE id = ?", [$newCredits, $userId]);
echo "<h1>Kredi verildi!</h1>";
echo "<p>User ID $userId artık $newCredits krediye sahip.</p>";

// Tüm kullanıcıların kredisini göster
echo "<h2>Kullanıcı Kredileri:</h2>";
$users = $db->query("SELECT id, nickname, type, credits FROM users")->fetchAll();
echo "<pre>";
foreach ($users as $u) {
    echo "ID: {$u['id']} - {$u['nickname']} ({$u['type']}) - Kredi: {$u['credits']}\n";
}
echo "</pre>";

// bot_call_history tablosu var mı?
echo "<h2>Tablo Kontrolleri:</h2>";
$tables = ['bot_call_history', 'bot_call_blocks', 'user_media_views'];
foreach ($tables as $table) {
    try {
        $result = $db->query("SHOW TABLES LIKE ?", [$table])->fetch();
        if ($result) {
            echo "<p style='color:green;'>✓ $table tablosu VAR</p>";
        } else {
            echo "<p style='color:red;'>✗ $table tablosu YOK!</p>";
        }
    } catch (Exception $e) {
        echo "<p style='color:red;'>✗ $table kontrol hatası: " . $e->getMessage() . "</p>";
    }
}

// Settings tablosunda arama maliyetleri var mı?
echo "<h2>Arama Maliyetleri:</h2>";
$settings = $db->query("SELECT setting_key, setting_value FROM settings WHERE setting_key LIKE '%call%'")->fetchAll();
if (empty($settings)) {
    echo "<p style='color:orange;'>Arama maliyet ayarları bulunamadı - varsayılan değerler kullanılacak.</p>";
} else {
    echo "<pre>";
    print_r($settings);
    echo "</pre>";
}
