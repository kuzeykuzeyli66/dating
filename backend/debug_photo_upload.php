<?php
/**
 * Debug Photo Upload - Hata tespiti için
 */

// Hataları göster
ini_set('display_errors', 1);
error_reporting(E_ALL);

require_once __DIR__ . '/autoload.php';

use App\Core\Database;
use App\Models\User;
use App\Services\SettingsService;
use App\Services\MediaService;

echo "<h1>Fotoğraf Upload Debug</h1>";

// 1. Database bağlantı kontrolü
echo "<h2>1. Database Bağlantısı</h2>";
try {
    $db = Database::getInstance();
    echo "✅ Database bağlantısı OK<br>";
} catch (\Exception $e) {
    echo "❌ Database HATA: " . $e->getMessage() . "<br>";
    exit;
}

// 2. system_settings tablosu kontrolü
echo "<h2>2. system_settings Tablosu</h2>";
try {
    $settings = $db->query("SELECT COUNT(*) as cnt FROM system_settings")->fetch();
    echo "✅ system_settings tablosu var, {$settings['cnt']} kayıt<br>";
} catch (\Exception $e) {
    echo "❌ system_settings tablosu YOK: " . $e->getMessage() . "<br>";
    echo "<p style='color:orange;'>⚠️ Tablo oluşturulmalı!</p>";
}

// 3. user_media tablosu kontrolü
echo "<h2>3. user_media Tablosu</h2>";
try {
    $media = $db->query("SELECT COUNT(*) as cnt FROM user_media")->fetch();
    echo "✅ user_media tablosu var, {$media['cnt']} kayıt<br>";
} catch (\Exception $e) {
    echo "❌ user_media tablosu YOK: " . $e->getMessage() . "<br>";
}

// 4. user_profiles tablosu kontrolü
echo "<h2>4. user_profiles Tablosu</h2>";
try {
    $profiles = $db->query("SELECT COUNT(*) as cnt FROM user_profiles")->fetch();
    echo "✅ user_profiles tablosu var, {$profiles['cnt']} kayıt<br>";
} catch (\Exception $e) {
    echo "❌ user_profiles tablosu YOK: " . $e->getMessage() . "<br>";
}

// 5. User model kontrolü
echo "<h2>5. User Model</h2>";
try {
    $user = User::find(7);
    if ($user) {
        echo "✅ User::find(7) çalışıyor: {$user->nickname}<br>";
        echo "Krediler: {$user->credits}<br>";
    } else {
        echo "⚠️ User ID 7 bulunamadı<br>";
    }
} catch (\Exception $e) {
    echo "❌ User::find HATA: " . $e->getMessage() . "<br>";
}

// 6. SettingsService kontrolü
echo "<h2>6. SettingsService</h2>";
try {
    $cost = SettingsService::getCost('add_profile_photo');
    echo "✅ add_profile_photo maliyeti: {$cost} kredi<br>";
} catch (\Exception $e) {
    echo "❌ SettingsService HATA: " . $e->getMessage() . "<br>";
}

// 7. MediaService kontrolü
echo "<h2>7. MediaService</h2>";
try {
    $mediaService = new MediaService();
    echo "✅ MediaService oluşturuldu<br>";
} catch (\Exception $e) {
    echo "❌ MediaService HATA: " . $e->getMessage() . "<br>";
}

// 8. Upload dizini kontrolü
echo "<h2>8. Upload Dizini</h2>";
$uploadDir = __DIR__ . '/uploads/profiles';
if (is_dir($uploadDir)) {
    echo "✅ uploads/profiles dizini var<br>";
    if (is_writable($uploadDir)) {
        echo "✅ Yazma izni var<br>";
    } else {
        echo "❌ Yazma izni YOK!<br>";
    }
} else {
    echo "❌ uploads/profiles dizini YOK<br>";
    echo "<p>Oluşturuluyor...</p>";
    if (mkdir($uploadDir, 0755, true)) {
        echo "✅ Dizin oluşturuldu<br>";
    } else {
        echo "❌ Dizin oluşturulamadı!<br>";
    }
}

echo "<hr><p>Debug tamamlandı. Hatalar varsa yukarıda görünecek.</p>";
