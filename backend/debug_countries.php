<?php
/**
 * Debug: Countries tablosunu kontrol et ve ülkeleri ekle
 */
require_once __DIR__ . '/config/database.php';
require_once __DIR__ . '/Core/Database.php';

use App\Core\Database;

$db = Database::getInstance();

echo "<pre>";
echo "=== COUNTRIES TABLOSU DEBUG ===\n\n";

// Mevcut ülkeleri göster
echo "1. MEVCUT ÜLKELER:\n";
echo str_repeat("-", 50) . "\n";
$countries = $db->query("SELECT * FROM countries ORDER BY id")->fetchAll();
if (empty($countries)) {
    echo "❌ Tabloda hiç ülke yok!\n";
} else {
    foreach ($countries as $c) {
        echo "ID: {$c['id']}, Code: {$c['code']}, Name: {$c['name']}, Active: {$c['is_active']}\n";
    }
}

echo "\n2. TABLO YAPISI:\n";
echo str_repeat("-", 50) . "\n";
try {
    $columns = $db->query("SHOW COLUMNS FROM countries")->fetchAll();
    foreach ($columns as $col) {
        echo "{$col['Field']} - {$col['Type']}\n";
    }
} catch (Exception $e) {
    echo "Hata: " . $e->getMessage() . "\n";
}

// Ülkeleri ekle/güncelle
echo "\n3. ÜLKELER EKLENİYOR/GÜNCELLENİYOR:\n";
echo str_repeat("-", 50) . "\n";

$countryData = [
    ['TUR', 'Türkiye', 'Turkey', '+90', 1],
    ['DEU', 'Almanya', 'Germany', '+49', 2],
    ['NLD', 'Hollanda', 'Netherlands', '+31', 3],
    ['FRA', 'Fransa', 'France', '+33', 4],
    ['GBR', 'İngiltere', 'United Kingdom', '+44', 5],
    ['USA', 'Amerika', 'United States', '+1', 6],
    ['AUT', 'Avusturya', 'Austria', '+43', 7],
    ['BEL', 'Belçika', 'Belgium', '+32', 8],
    ['CHE', 'İsviçre', 'Switzerland', '+41', 9],
    ['SWE', 'İsveç', 'Sweden', '+46', 10],
    ['NOR', 'Norveç', 'Norway', '+47', 11],
    ['DNK', 'Danimarka', 'Denmark', '+45', 12],
];

foreach ($countryData as $c) {
    try {
        // Önce var mı kontrol et
        $exists = $db->query("SELECT id FROM countries WHERE code = ?", [$c[0]])->fetch();

        if ($exists) {
            // Güncelle ve is_active = 1 yap
            $db->query(
                "UPDATE countries SET name = ?, name_tr = ?, name_en = ?, is_active = 1, sort_order = ? WHERE code = ?",
                [$c[1], $c[1], $c[2], $c[4], $c[0]]
            );
            echo "✅ Güncellendi: {$c[1]} (is_active = 1)\n";
        } else {
            // Ekle
            $db->query(
                "INSERT INTO countries (code, name, name_tr, name_en, phone_code, is_active, sort_order) VALUES (?, ?, ?, ?, ?, 1, ?)",
                [$c[0], $c[1], $c[1], $c[2], $c[3], $c[4]]
            );
            echo "✅ Eklendi: {$c[1]}\n";
        }
    } catch (Exception $e) {
        echo "⚠️ {$c[1]}: " . $e->getMessage() . "\n";
    }
}

echo "\n4. GÜNCELLEME SONRASI ÜLKELER:\n";
echo str_repeat("-", 50) . "\n";
$countries = $db->query("SELECT * FROM countries WHERE is_active = 1 ORDER BY sort_order")->fetchAll();
foreach ($countries as $c) {
    echo "ID: {$c['id']}, {$c['name']} - Active: {$c['is_active']}\n";
}

echo "\n✅ TAMAMLANDI!\n";
echo "</pre>";
