<?php
/**
 * Medya Açma Kredi Ayarlarını Veritabanına Ekle
 */
require_once __DIR__ . '/config/database.php';
require_once __DIR__ . '/Core/Database.php';

use App\Core\Database;

$db = Database::getInstance();

echo "<pre>";
echo "=== MEDYA AÇMA KREDİ AYARLARI ===\n\n";

// Eklenecek ayarlar
$settings = [
    ['cost_unlock_photo', '10', 'Fotoğraf Açma Kredisi', 'media_unlock_costs', 'integer', 1],
    ['cost_unlock_video', '20', 'Video Açma Kredisi', 'media_unlock_costs', 'integer', 2],
    ['cost_unlock_audio', '15', 'Ses Açma Kredisi', 'media_unlock_costs', 'integer', 3],
];

foreach ($settings as $s) {
    try {
        // Var mı kontrol et
        $exists = $db->query("SELECT id FROM system_settings WHERE setting_key = ?", [$s[0]])->fetch();

        if ($exists) {
            echo "✅ Zaten mevcut: {$s[0]}\n";
        } else {
            $db->query("
                INSERT INTO system_settings (setting_key, setting_value, label, description, category, setting_type, sort_order, created_at)
                VALUES (?, ?, ?, ?, ?, ?, ?, NOW())
            ", [$s[0], $s[1], $s[2], $s[2], $s[3], $s[4], $s[5]]);
            echo "✅ Eklendi: {$s[0]} = {$s[1]} kredi\n";
        }
    } catch (Exception $e) {
        echo "⚠️ {$s[0]}: " . $e->getMessage() . "\n";
    }
}

echo "\n=== MEVCUT AYARLAR ===\n";
$all = $db->query("SELECT setting_key, setting_value, category FROM system_settings WHERE category = 'media_unlock_costs' ORDER BY sort_order")->fetchAll();
foreach ($all as $a) {
    echo "{$a['setting_key']}: {$a['setting_value']} kredi\n";
}

echo "\n✅ TAMAMLANDI!\n";
echo "</pre>";
