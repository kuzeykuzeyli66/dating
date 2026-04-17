<?php
/**
 * Hatırlatma Botu Tabloları Oluştur
 * 
 * Bu script hatırlatma botu sistemi için gerekli tüm tabloları oluşturur:
 * 1. reminder_settings - Hatırlatma ayarları (3, 6, 12 saat)
 * 2. reminder_messages - Şablon mesajlar
 * 3. reminder_logs - Gönderim geçmişi
 */

require_once __DIR__ . '/config/database.php';
require_once __DIR__ . '/Core/Database.php';

use App\Core\Database;

$db = Database::getInstance();

echo "<pre>";
echo "╔══════════════════════════════════════════════════════════════╗\n";
echo "║         HATIRLATMA BOTU TABLOLARI OLUŞTURULUYOR              ║\n";
echo "╚══════════════════════════════════════════════════════════════╝\n\n";

// ============================================================================
// TABLO 1: reminder_settings
// ============================================================================
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n";
echo "📋 TABLO 1: reminder_settings\n";
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n";

try {
    $db->query("
        CREATE TABLE IF NOT EXISTS reminder_settings (
            id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
            hours_inactive INT NOT NULL COMMENT 'Kaç saat inaktif kalınca tetiklensin',
            min_messages INT NOT NULL DEFAULT 1 COMMENT 'Minimum gönderilecek mesaj sayısı',
            max_messages INT NOT NULL DEFAULT 3 COMMENT 'Maximum gönderilecek mesaj sayısı',
            min_interval_seconds INT NOT NULL DEFAULT 60 COMMENT 'Mesajlar arası minimum bekleme (saniye)',
            max_interval_seconds INT NOT NULL DEFAULT 300 COMMENT 'Mesajlar arası maximum bekleme (saniye)',
            is_active TINYINT(1) NOT NULL DEFAULT 1 COMMENT 'Aktif mi?',
            priority INT NOT NULL DEFAULT 0 COMMENT 'Öncelik sırası (düşük = önce)',
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP NULL ON UPDATE CURRENT_TIMESTAMP,
            
            UNIQUE KEY uk_hours (hours_inactive),
            INDEX idx_active (is_active),
            INDEX idx_priority (priority)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
        COMMENT='Hatırlatma botu ayarları - her zaman dilimi için ayrı ayar'
    ");
    echo "✅ reminder_settings tablosu oluşturuldu\n";
} catch (Exception $e) {
    if (strpos($e->getMessage(), 'already exists') !== false) {
        echo "ℹ️ reminder_settings tablosu zaten mevcut\n";
    } else {
        echo "❌ Hata: " . $e->getMessage() . "\n";
    }
}

// ============================================================================
// TABLO 2: reminder_messages
// ============================================================================
echo "\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n";
echo "📋 TABLO 2: reminder_messages\n";
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n";

try {
    $db->query("
        CREATE TABLE IF NOT EXISTS reminder_messages (
            id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
            setting_id INT UNSIGNED NULL COMMENT 'Belirli bir ayar için mi? NULL = hepsi için geçerli',
            message_text TEXT NOT NULL COMMENT 'Mesaj içeriği',
            message_type ENUM('text', 'photo', 'video', 'audio') NOT NULL DEFAULT 'text' COMMENT 'Mesaj tipi',
            media_path VARCHAR(255) NULL COMMENT 'Medya dosyası yolu (photo/video/audio için)',
            gender_target ENUM('all', 'male', 'female') NOT NULL DEFAULT 'all' COMMENT 'Hedef cinsiyet',
            is_active TINYINT(1) NOT NULL DEFAULT 1 COMMENT 'Aktif mi?',
            sort_order INT NOT NULL DEFAULT 0 COMMENT 'Sıralama',
            usage_count INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Kaç kez kullanıldı',
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP NULL ON UPDATE CURRENT_TIMESTAMP,
            
            INDEX idx_setting (setting_id),
            INDEX idx_active (is_active),
            INDEX idx_type (message_type),
            INDEX idx_gender (gender_target),
            
            FOREIGN KEY (setting_id) REFERENCES reminder_settings(id) ON DELETE SET NULL
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
        COMMENT='Hatırlatma mesaj şablonları'
    ");
    echo "✅ reminder_messages tablosu oluşturuldu\n";
} catch (Exception $e) {
    if (strpos($e->getMessage(), 'already exists') !== false) {
        echo "ℹ️ reminder_messages tablosu zaten mevcut\n";
    } else {
        echo "❌ Hata: " . $e->getMessage() . "\n";
    }
}

// ============================================================================
// TABLO 3: reminder_logs
// ============================================================================
echo "\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n";
echo "📋 TABLO 3: reminder_logs\n";
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n";

try {
    $db->query("
        CREATE TABLE IF NOT EXISTS reminder_logs (
            id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
            customer_id INT UNSIGNED NOT NULL COMMENT 'Mesaj gönderilen müşteri ID',
            bot_id INT UNSIGNED NOT NULL COMMENT 'Mesajı gönderen bot ID',
            setting_id INT UNSIGNED NOT NULL COMMENT 'Hangi ayar tetikledi',
            message_id INT UNSIGNED NULL COMMENT 'Hangi mesaj şablonu kullanıldı',
            conversation_id INT UNSIGNED NULL COMMENT 'Hangi sohbete gönderildi',
            messages_sent INT NOT NULL DEFAULT 0 COMMENT 'Toplam gönderilen mesaj sayısı',
            hours_inactive INT NOT NULL COMMENT 'Müşteri kaç saattir inaktifti',
            status ENUM('success', 'failed', 'skipped') NOT NULL DEFAULT 'success' COMMENT 'İşlem durumu',
            error_message VARCHAR(500) NULL COMMENT 'Hata mesajı (varsa)',
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            
            INDEX idx_customer (customer_id),
            INDEX idx_bot (bot_id),
            INDEX idx_setting (setting_id),
            INDEX idx_conversation (conversation_id),
            INDEX idx_status (status),
            INDEX idx_created (created_at),
            INDEX idx_customer_date (customer_id, created_at)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
        COMMENT='Hatırlatma gönderim geçmişi ve logları'
    ");
    echo "✅ reminder_logs tablosu oluşturuldu\n";
} catch (Exception $e) {
    if (strpos($e->getMessage(), 'already exists') !== false) {
        echo "ℹ️ reminder_logs tablosu zaten mevcut\n";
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
    // [hours_inactive, min_messages, max_messages, min_interval, max_interval, priority]
    [3, 1, 2, 60, 180, 1],   // 3 saat: 1-2 mesaj, 60-180 saniye aralık
    [6, 2, 4, 45, 120, 2],   // 6 saat: 2-4 mesaj, 45-120 saniye aralık
    [12, 3, 5, 30, 90, 3],   // 12 saat: 3-5 mesaj, 30-90 saniye aralık
];

foreach ($defaultSettings as $setting) {
    try {
        $exists = $db->query("SELECT id FROM reminder_settings WHERE hours_inactive = ?", [$setting[0]])->fetch();

        if ($exists) {
            echo "ℹ️ {$setting[0]} saat ayarı zaten mevcut (ID: {$exists['id']})\n";
        } else {
            $db->query("
                INSERT INTO reminder_settings 
                (hours_inactive, min_messages, max_messages, min_interval_seconds, max_interval_seconds, priority, is_active)
                VALUES (?, ?, ?, ?, ?, ?, 1)
            ", $setting);
            echo "✅ {$setting[0]} saat ayarı eklendi\n";
        }
    } catch (Exception $e) {
        echo "⚠️ {$setting[0]} saat: " . $e->getMessage() . "\n";
    }
}

// ============================================================================
// ÖRNEK MESAJLAR EKLE
// ============================================================================
echo "\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n";
echo "📝 ÖRNEK MESAJLAR EKLENİYOR\n";
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n";

$defaultMessages = [
    // Genel mesajlar (tüm zaman dilimleri için)
    ['Merhaba, nasılsın? Seni özledim 💕', 'all'],
    ['Selam! Bugün nasıl geçiyor?', 'all'],
    ['Hey, uzun zamandır görüşemedik 😊', 'all'],
    ['Ne yapıyorsun? Merak ettim...', 'all'],
    ['Seninle konuşmak istiyorum 💬', 'all'],

    // Erkeklere özel
    ['Selam yakışıklı, neredesin? 😍', 'male'],
    ['Seni düşünüyordum... 💭', 'male'],

    // Kadınlara özel
    ['Merhaba güzellik, seni merak ettim 💖', 'female'],
    ['Nasılsın tatlım? 🌸', 'female'],
];

$insertedCount = 0;
foreach ($defaultMessages as $msg) {
    try {
        // Aynı mesaj var mı kontrol et
        $exists = $db->query("SELECT id FROM reminder_messages WHERE message_text = ?", [$msg[0]])->fetch();

        if (!$exists) {
            $db->query("
                INSERT INTO reminder_messages (message_text, message_type, gender_target, is_active, sort_order)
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
// ÖZET
// ============================================================================
echo "\n╔══════════════════════════════════════════════════════════════╗\n";
echo "║                         ÖZET                                  ║\n";
echo "╚══════════════════════════════════════════════════════════════╝\n\n";

$settingsCount = $db->query("SELECT COUNT(*) as c FROM reminder_settings")->fetch()['c'];
$messagesCount = $db->query("SELECT COUNT(*) as c FROM reminder_messages")->fetch()['c'];
$logsCount = $db->query("SELECT COUNT(*) as c FROM reminder_logs")->fetch()['c'];

echo "📊 Tablo İstatistikleri:\n";
echo "   ├── reminder_settings: $settingsCount kayıt\n";
echo "   ├── reminder_messages: $messagesCount kayıt\n";
echo "   └── reminder_logs: $logsCount kayıt\n";

echo "\n🎯 Ayarlar:\n";
$settings = $db->query("SELECT * FROM reminder_settings ORDER BY hours_inactive")->fetchAll();
foreach ($settings as $s) {
    $status = $s['is_active'] ? '✅' : '❌';
    echo "   $status {$s['hours_inactive']} saat: {$s['min_messages']}-{$s['max_messages']} mesaj, ";
    echo "{$s['min_interval_seconds']}-{$s['max_interval_seconds']} sn aralık\n";
}

echo "\n✅ HATIRLATMA BOTU TABLOLARI TAMAMLANDI!\n";

// ============================================================================
// MESSAGES TABLOSUNA KOLON EKLE
// ============================================================================
echo "\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n";
echo "📋 MESSAGES TABLOSU GÜNCELLENİYOR\n";
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n";

try {
    $db->query("ALTER TABLE messages ADD COLUMN is_from_reminder_bot TINYINT(1) DEFAULT 0 COMMENT 'Hatırlatma botundan mı?'");
    echo "✅ is_from_reminder_bot kolonu eklendi\n";
} catch (Exception $e) {
    if (strpos($e->getMessage(), 'Duplicate column') !== false) {
        echo "ℹ️ is_from_reminder_bot kolonu zaten mevcut\n";
    } else {
        echo "⚠️ Kolon eklenemedi: " . $e->getMessage() . "\n";
    }
}

echo "</pre>";
