<?php
/**
 * MediaController uploadPhoto Test
 * Hata detayını görmek için
 */

ini_set('display_errors', 1);
error_reporting(E_ALL);

require_once __DIR__ . '/autoload.php';

use App\Core\Database;
use App\Models\User;
use App\Services\SettingsService;
use App\Services\MediaService;

echo "<h1>MediaController::uploadPhoto Test</h1>";

// Test için kullanıcı
$userId = 7;
$user = User::find($userId);

if (!$user) {
    die("❌ User bulunamadı");
}

echo "<p>✅ User: {$user->nickname}, Krediler: {$user->credits}</p>";

// MediaService test
echo "<h2>MediaService Upload Test (Simülasyon)</h2>";

$mediaService = new MediaService();

// Fake file - sadece hata mesajını görmek için
$fakeFile = [
    'name' => 'test.jpg',
    'type' => 'image/jpeg',
    'tmp_name' => '/tmp/test.jpg',
    'error' => 0,
    'size' => 1024
];

echo "<p>Fake dosya oluşturuldu: test.jpg</p>";

// Database işlemlerini test et
$db = Database::getInstance();

echo "<h2>Database İşlemleri Test</h2>";

// 1. Mevcut fotoğraf sayısı
try {
    $existingPhotos = $db->query(
        "SELECT COUNT(*) as count FROM user_media WHERE user_id = ? AND type = 'photo'",
        [$userId]
    )->fetch()['count'];
    echo "<p>✅ Mevcut fotoğraf sayısı: {$existingPhotos}</p>";
} catch (\Exception $e) {
    echo "<p>❌ user_media sorgu hatası: " . $e->getMessage() . "</p>";
}

// 2. Settings cost
try {
    $photoCreditCost = SettingsService::getCost('add_profile_photo');
    echo "<p>✅ Fotoğraf maliyeti: {$photoCreditCost} kredi</p>";
} catch (\Exception $e) {
    echo "<p>❌ SettingsService hatası: " . $e->getMessage() . "</p>";
}

// 3. User spendCredits test
echo "<h2>User::spendCredits Test</h2>";
try {
    // Bu metod var mı kontrol et
    if (method_exists($user, 'spendCredits')) {
        echo "<p>✅ User::spendCredits metodu mevcut</p>";
    } else {
        echo "<p>❌ User::spendCredits metodu YOK!</p>";
    }
} catch (\Exception $e) {
    echo "<p>❌ Hata: " . $e->getMessage() . "</p>";
}

// 4. user_profiles tablosu profile_photo kolonunu kontrol et
echo "<h2>user_profiles Tablo Yapısı</h2>";
try {
    $columns = $db->query("SHOW COLUMNS FROM user_profiles")->fetchAll();
    $columnNames = array_column($columns, 'Field');

    if (in_array('profile_photo', $columnNames)) {
        echo "<p>✅ profile_photo kolonu mevcut</p>";
    } else {
        echo "<p>❌ profile_photo kolonu YOK!</p>";
        echo "<pre>" . print_r($columnNames, true) . "</pre>";
    }
} catch (\Exception $e) {
    echo "<p>❌ Tablo sorgu hatası: " . $e->getMessage() . "</p>";
}

// 5. user_media tablosu yapısını kontrol et
echo "<h2>user_media Tablo Yapısı</h2>";
try {
    $columns = $db->query("SHOW COLUMNS FROM user_media")->fetchAll();
    $columnNames = array_column($columns, 'Field');

    echo "<p>Kolonlar: " . implode(', ', $columnNames) . "</p>";

    // Gerekli kolonlar
    $required = ['id', 'user_id', 'type', 'file_path', 'file_name', 'file_size', 'mime_type', 'is_profile_photo', 'sort_order', 'is_approved'];
    $missing = array_diff($required, $columnNames);

    if (empty($missing)) {
        echo "<p>✅ Tüm gerekli kolonlar mevcut</p>";
    } else {
        echo "<p>❌ Eksik kolonlar: " . implode(', ', $missing) . "</p>";
    }
} catch (\Exception $e) {
    echo "<p>❌ Tablo sorgu hatası: " . $e->getMessage() . "</p>";
}

echo "<hr><p>Test tamamlandı.</p>";
