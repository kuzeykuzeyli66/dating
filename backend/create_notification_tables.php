<?php
/**
 * DatingTP - Notification Tables Creation Script
 * notifications ve user_devices tablolarını oluşturur
 */

// Hata gösterimi
ini_set('display_errors', 1);
ini_set('display_startup_errors', 1);
error_reporting(E_ALL);

// Output buffering kapalı
ob_implicit_flush(true);
if (ob_get_level())
    ob_end_flush();

// Config dosyasını array olarak yükle
$dbConfig = require __DIR__ . '/config/database.php';

$dbHost = $dbConfig['host'];
$dbName = $dbConfig['database'];
$dbUser = $dbConfig['username'];
$dbPass = $dbConfig['password'];

echo "<h2>Notification Tables Oluşturma</h2>";
echo "<p>Database: " . $dbName . " @ " . $dbHost . "</p>";
flush();

try {
    $pdo = new PDO(
        "mysql:host=" . $dbHost . ";dbname=" . $dbName . ";charset=utf8mb4",
        $dbUser,
        $dbPass,
        [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]
    );

    echo "<p style='color:green;'>✓ Veritabanı bağlantısı başarılı</p>";
    flush();

    // ============================================
    // 1. notifications tablosu
    // ============================================
    echo "<h3>1. notifications tablosu</h3>";

    $pdo->exec("
        CREATE TABLE IF NOT EXISTS notifications (
            id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
            user_id INT UNSIGNED NOT NULL COMMENT 'Bildirim alacak kullanıcı',
            type VARCHAR(50) NOT NULL COMMENT 'match, message, like, gift, video_call, audio_call, story, credit_earned, low_credit, admin_broadcast',
            title VARCHAR(255) NOT NULL COMMENT 'Bildirim başlığı',
            body TEXT NOT NULL COMMENT 'Bildirim içeriği',
            data JSON NULL COMMENT 'Ek veriler (screen, sender_id, etc.)',
            priority ENUM('low', 'normal', 'high') DEFAULT 'normal' COMMENT 'Bildirim önceliği',
            is_read TINYINT(1) UNSIGNED DEFAULT 0 COMMENT 'Okundu mu?',
            read_at DATETIME NULL COMMENT 'Okunma zamanı',
            push_sent TINYINT(1) UNSIGNED DEFAULT 0 COMMENT 'Push gönderildi mi?',
            push_sent_at DATETIME NULL COMMENT 'Push gönderim zamanı',
            created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
            
            INDEX idx_user_unread (user_id, is_read, created_at DESC),
            INDEX idx_user_type (user_id, type),
            INDEX idx_created (created_at DESC),
            
            FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Kullanıcı bildirimleri'
    ");
    echo "<p style='color:green;'>✓ notifications tablosu oluşturuldu/zaten var</p>";

    // ============================================
    // 2. user_devices tablosu (FCM token)
    // ============================================
    echo "<h3>2. user_devices tablosu</h3>";

    $pdo->exec("
        CREATE TABLE IF NOT EXISTS user_devices (
            id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
            user_id INT UNSIGNED NOT NULL COMMENT 'Kullanıcı ID',
            fcm_token VARCHAR(255) NOT NULL COMMENT 'Firebase Cloud Messaging token',
            device_type ENUM('android', 'ios') NOT NULL COMMENT 'Cihaz tipi',
            device_model VARCHAR(100) NULL COMMENT 'Cihaz modeli',
            app_version VARCHAR(20) NULL COMMENT 'Uygulama versiyonu',
            is_active TINYINT(1) UNSIGNED DEFAULT 1 COMMENT 'Token aktif mi?',
            created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
            
            UNIQUE KEY uk_fcm_token (fcm_token),
            INDEX idx_user_active (user_id, is_active),
            INDEX idx_token (fcm_token),
            
            FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Kullanıcı cihazları ve FCM tokenları'
    ");
    echo "<p style='color:green;'>✓ user_devices tablosu oluşturuldu/zaten var</p>";

    // ============================================
    // 3. notification_settings tablosu (Tercihleri)
    // ============================================
    echo "<h3>3. notification_settings tablosu</h3>";

    $pdo->exec("
        CREATE TABLE IF NOT EXISTS notification_settings (
            id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
            user_id INT UNSIGNED NOT NULL COMMENT 'Kullanıcı ID',
            
            -- Bildirim türleri
            match_enabled TINYINT(1) UNSIGNED DEFAULT 1 COMMENT 'Eşleşme bildirimleri',
            message_enabled TINYINT(1) UNSIGNED DEFAULT 1 COMMENT 'Mesaj bildirimleri',
            like_enabled TINYINT(1) UNSIGNED DEFAULT 1 COMMENT 'Beğeni bildirimleri',
            gift_enabled TINYINT(1) UNSIGNED DEFAULT 1 COMMENT 'Hediye bildirimleri',
            call_enabled TINYINT(1) UNSIGNED DEFAULT 1 COMMENT 'Arama bildirimleri',
            story_enabled TINYINT(1) UNSIGNED DEFAULT 1 COMMENT 'Story bildirimleri',
            credit_enabled TINYINT(1) UNSIGNED DEFAULT 1 COMMENT 'Kredi bildirimleri',
            marketing_enabled TINYINT(1) UNSIGNED DEFAULT 0 COMMENT 'Pazarlama bildirimleri',
            
            -- Genel tercihler
            push_enabled TINYINT(1) UNSIGNED DEFAULT 1 COMMENT 'Tüm push bildirimleri',
            sound_enabled TINYINT(1) UNSIGNED DEFAULT 1 COMMENT 'Bildirim sesi',
            vibration_enabled TINYINT(1) UNSIGNED DEFAULT 1 COMMENT 'Titreşim',
            
            -- Sessiz saatler
            quiet_hours_enabled TINYINT(1) UNSIGNED DEFAULT 0 COMMENT 'Sessiz saatler aktif mi',
            quiet_start_time TIME NULL COMMENT 'Sessiz saat başlangıç (örn: 22:00)',
            quiet_end_time TIME NULL COMMENT 'Sessiz saat bitiş (örn: 08:00)',
            
            created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
            
            UNIQUE KEY uk_user (user_id),
            FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Kullanıcı bildirim tercihleri'
    ");
    echo "<p style='color:green;'>✓ notification_settings tablosu oluşturuldu/zaten var</p>";

    // ============================================
    // Özet
    // ============================================
    echo "<hr><h3>✅ Tüm Tablolar Başarıyla Oluşturuldu!</h3>";
    echo "<ul>";
    echo "<li><strong>notifications</strong> - Kullanıcı bildirimleri</li>";
    echo "<li><strong>user_devices</strong> - FCM token'ları</li>";
    echo "<li><strong>notification_settings</strong> - Bildirim tercihleri</li>";
    echo "</ul>";

} catch (PDOException $e) {
    echo "<p style='color:red;'>HATA: " . $e->getMessage() . "</p>";
}
?>