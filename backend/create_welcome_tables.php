<?php
/**
 * Karşılama Botu Tabloları Oluştur
 * 
 * Online kullanıcılara mesaj gönderme sistemi:
 * 1. welcome_settings - Ayarlar (yeni online, 15dk, 30dk)
 * 2. welcome_messages - Şablon mesajlar
 * 3. welcome_logs - Gönderim geçmişi
 */

require_once __DIR__ . '/config/database.php';
require_once __DIR__ . '/Core/Database.php';

use App\Core\Database;

$db = Database::getInstance();

echo "<pre>";
echo "╔══════════════════════════════════════════════════════════════╗\n";
echo "║         KARŞILAMA BOTU TABLOLARI OLUŞTURULUYOR               ║\n";
echo "╚══════════════════════════════════════════════════════════════╝\n\n";

// ============================================================================
// TABLO 1: welcome_settings
// ============================================================================
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n";
echo "📋 TABLO 1: welcome_settings\n";
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n";

try {
    $db->query("
        CREATE TABLE IF NOT EXISTS welcome_settings (
            id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
            minutes_online INT NOT NULL COMMENT 'Kaç dakika online olduktan sonra tetiklensin (0=yeni)',
            min_messages INT NOT NULL DEFAULT 1 COMMENT 'Minimum gönderilecek mesaj sayısı',
            max_messages INT NOT NULL DEFAULT 3 COMMENT 'Maximum gönderilecek mesaj sayısı',
            min_interval_seconds INT NOT NULL DEFAULT 30 COMMENT 'Mesajlar arası minimum bekleme (saniye)',
            max_interval_seconds INT NOT NULL DEFAULT 120 COMMENT 'Mesajlar arası maximum bekleme (saniye)',
            is_active TINYINT(1) NOT NULL DEFAULT 1 COMMENT 'Aktif mi?',
            priority INT NOT NULL DEFAULT 0 COMMENT 'Öncelik sırası',
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP NULL ON UPDATE CURRENT_TIMESTAMP,
            
            UNIQUE KEY uk_minutes (minutes_online),
            INDEX idx_active (is_active)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
        COMMENT='Karşılama botu ayarları - online süresine göre'
    ");
    echo "✅ welcome_settings tablosu oluşturuldu\n";
} catch (Exception $e) {
    if (strpos($e->getMessage(), 'already exists') !== false) {
        echo "ℹ️ welcome_settings tablosu zaten mevcut\n";
    } else {
        echo "❌ Hata: " . $e->getMessage() . "\n";
    }
}

// ============================================================================
// TABLO 2: welcome_messages
// ============================================================================
echo "\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n";
echo "📋 TABLO 2: welcome_messages\n";
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n";

try {
    $db->query("
        CREATE TABLE IF NOT EXISTS welcome_messages (
            id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
            setting_id INT UNSIGNED NULL COMMENT 'Belirli bir ayar için mi? NULL = hepsi için',
            message_text TEXT NOT NULL COMMENT 'Mesaj içeriği',
            message_type ENUM('text', 'photo', 'video', 'audio') NOT NULL DEFAULT 'text',
            media_path VARCHAR(255) NULL COMMENT 'Medya dosyası yolu',
            gender_target ENUM('all', 'male', 'female') NOT NULL DEFAULT 'all',
            is_active TINYINT(1) NOT NULL DEFAULT 1,
            sort_order INT NOT NULL DEFAULT 0,
            usage_count INT UNSIGNED NOT NULL DEFAULT 0,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP NULL ON UPDATE CURRENT_TIMESTAMP,
            
            INDEX idx_setting (setting_id),
            INDEX idx_active (is_active),
            
            FOREIGN KEY (setting_id) REFERENCES welcome_settings(id) ON DELETE SET NULL
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
        COMMENT='Karşılama mesaj şablonları'
    ");
    echo "✅ welcome_messages tablosu oluşturuldu\n";
} catch (Exception $e) {
    if (strpos($e->getMessage(), 'already exists') !== false) {
        echo "ℹ️ welcome_messages tablosu zaten mevcut\n";
    } else {
        echo "❌ Hata: " . $e->getMessage() . "\n";
    }
}

// ============================================================================
// TABLO 3: welcome_logs
// ============================================================================
echo "\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n";
echo "📋 TABLO 3: welcome_logs\n";
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n";

try {
    $db->query("
        CREATE TABLE IF NOT EXISTS welcome_logs (
            id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
            customer_id INT UNSIGNED NOT NULL,
            bot_id INT UNSIGNED NOT NULL,
            setting_id INT UNSIGNED NOT NULL,
            message_id INT UNSIGNED NULL,
            conversation_id INT UNSIGNED NULL,
            messages_sent INT NOT NULL DEFAULT 0,
            minutes_online INT NOT NULL,
            status ENUM('success', 'failed', 'skipped') NOT NULL DEFAULT 'success',
            error_message VARCHAR(500) NULL,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            
            INDEX idx_customer (customer_id),
            INDEX idx_bot (bot_id),
            INDEX idx_created (created_at),
            INDEX idx_customer_date (customer_id, created_at)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
        COMMENT='Karşılama gönderim geçmişi'
    ");
    echo "✅ welcome_logs tablosu oluşturuldu\n";
} catch (Exception $e) {
    if (strpos($e->getMessage(), 'already exists') !== false) {
        echo "ℹ️ welcome_logs tablosu zaten mevcut\n";
    } else {
        echo "❌ Hata: " . $e->getMessage() . "\n";
    }
}

// ============================================================================
// VARSAYILAN AYARLARI EKLE
// ============================================================================
echo "\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n";
echo "⚙️ VARSAYILAN AYARLAR EKLENİYOR\n";
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n";

$defaultSettings = [
    // [minutes_online, min_messages, max_messages, min_interval, max_interval, priority]
    [0, 1, 2, 30, 90, 1],    // Yeni online (0 dk)
    [15, 1, 3, 30, 120, 2],  // 15 dakika online
    [30, 2, 4, 30, 90, 3],   // 30 dakika online
];

foreach ($defaultSettings as $setting) {
    try {
        $exists = $db->query("SELECT id FROM welcome_settings WHERE minutes_online = ?", [$setting[0]])->fetch();

        if ($exists) {
            echo "ℹ️ {$setting[0]} dakika ayarı zaten mevcut\n";
        } else {
            $db->query("
                INSERT INTO welcome_settings 
                (minutes_online, min_messages, max_messages, min_interval_seconds, max_interval_seconds, priority, is_active)
                VALUES (?, ?, ?, ?, ?, ?, 1)
            ", $setting);
            $label = $setting[0] == 0 ? 'Yeni Online' : "{$setting[0]} Dakika";
            echo "✅ $label ayarı eklendi\n";
        }
    } catch (Exception $e) {
        echo "⚠️ {$setting[0]} dakika: " . $e->getMessage() . "\n";
    }
}

// ============================================================================
// ÖRNEK MESAJLAR EKLE
// ============================================================================
echo "\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n";
echo "📝 ÖRNEK MESAJLAR EKLENİYOR\n";
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n";

$defaultMessages = [
    ['Merhaba! Hoş geldin 💕', 'all'],
    ['Selam, nasılsın? 😊', 'all'],
    ['Hey! Seni görmek güzel 🌟', 'all'],
    ['Merhaba, tanışmak ister misin?', 'all'],
    ['Selam yakışıklı, nasılsın? 😍', 'male'],
    ['Merhaba güzelim, hoş geldin 💖', 'female'],
];

$insertedCount = 0;
foreach ($defaultMessages as $msg) {
    try {
        $exists = $db->query("SELECT id FROM welcome_messages WHERE message_text = ?", [$msg[0]])->fetch();

        if (!$exists) {
            $db->query("
                INSERT INTO welcome_messages (message_text, message_type, gender_target, is_active, sort_order)
                VALUES (?, 'text', ?, 1, ?)
            ", [$msg[0], $msg[1], $insertedCount]);
            $insertedCount++;
        }
    } catch (Exception $e) {
        // Skip
    }
}

if ($insertedCount > 0) {
    echo "✅ $insertedCount örnek mesaj eklendi\n";
} else {
    echo "ℹ️ Örnek mesajlar zaten mevcut\n";
}

// ============================================================================
// MESSAGES TABLOSUNA KOLON EKLE
// ============================================================================
echo "\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n";
echo "📋 MESSAGES TABLOSU GÜNCELLENİYOR\n";
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n";

try {
    $db->query("ALTER TABLE messages ADD COLUMN is_from_welcome_bot TINYINT(1) NOT NULL DEFAULT 0 AFTER is_from_reminder_bot");
    echo "✅ is_from_welcome_bot kolonu eklendi\n";
} catch (Exception $e) {
    if (strpos($e->getMessage(), 'Duplicate column') !== false) {
        echo "ℹ️ is_from_welcome_bot kolonu zaten mevcut\n";
    } else {
        echo "⚠️ Kolon eklenemedi: " . $e->getMessage() . "\n";
    }
}

// ============================================================================
// ÖZET
// ============================================================================
echo "\n╔══════════════════════════════════════════════════════════════╗\n";
echo "║                         ÖZET                                  ║\n";
echo "╚══════════════════════════════════════════════════════════════╝\n\n";

$settingsCount = $db->query("SELECT COUNT(*) as c FROM welcome_settings")->fetch()['c'];
$messagesCount = $db->query("SELECT COUNT(*) as c FROM welcome_messages")->fetch()['c'];
$logsCount = $db->query("SELECT COUNT(*) as c FROM welcome_logs")->fetch()['c'];

echo "📊 Tablo İstatistikleri:\n";
echo "   ├── welcome_settings: $settingsCount kayıt\n";
echo "   ├── welcome_messages: $messagesCount kayıt\n";
echo "   └── welcome_logs: $logsCount kayıt\n";

echo "\n🎯 Ayarlar:\n";
$settings = $db->query("SELECT * FROM welcome_settings ORDER BY minutes_online")->fetchAll();
foreach ($settings as $s) {
    $status = $s['is_active'] ? '✅' : '❌';
    $label = $s['minutes_online'] == 0 ? 'Yeni Online' : "{$s['minutes_online']} Dakika";
    echo "   $status $label: {$s['min_messages']}-{$s['max_messages']} mesaj, ";
    echo "{$s['min_interval_seconds']}-{$s['max_interval_seconds']} sn aralık\n";
}

echo "\n✅ KARŞILAMA BOTU TABLOLARI TAMAMLANDI!\n";
echo "</pre>";
