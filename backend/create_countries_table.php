<?php
/**
 * Ülkeleri mevcut tablo yapısına göre ekle/güncelle
 */
require_once __DIR__ . '/config/database.php';
require_once __DIR__ . '/Core/Database.php';

use App\Core\Database;

$db = Database::getInstance();

echo "<pre>";
echo "=== ÜLKELER EKLENİYOR ===\n\n";

// Mevcut tablo yapısına uygun veriler
// code: 3 haneli ISO kodu, name: Türkçe, name_en: İngilizce
$countries = [
    ['TUR', 'Türkiye', 'Türkiye', 'Turkey', '+90', 39.0, 35.0],
    ['DEU', 'Almanya', 'Almanya', 'Germany', '+49', 51.0, 9.0],
    ['NLD', 'Hollanda', 'Hollanda', 'Netherlands', '+31', 52.0, 5.0],
    ['FRA', 'Fransa', 'Fransa', 'France', '+33', 46.0, 2.0],
    ['GBR', 'İngiltere', 'İngiltere', 'United Kingdom', '+44', 55.0, -3.0],
    ['USA', 'Amerika', 'Amerika', 'United States', '+1', 37.0, -95.0],
    ['AUT', 'Avusturya', 'Avusturya', 'Austria', '+43', 47.0, 13.0],
    ['BEL', 'Belçika', 'Belçika', 'Belgium', '+32', 50.0, 4.0],
    ['CHE', 'İsviçre', 'İsviçre', 'Switzerland', '+41', 46.0, 8.0],
    ['SWE', 'İsveç', 'İsveç', 'Sweden', '+46', 60.0, 18.0],
    ['NOR', 'Norveç', 'Norveç', 'Norway', '+47', 60.0, 8.0],
    ['DNK', 'Danimarka', 'Danimarka', 'Denmark', '+45', 56.0, 9.0],
];

foreach ($countries as $i => $country) {
    try {
        $db->query(
            "INSERT INTO countries (code, name, name_tr, name_en, phone_code, latitude, longitude, is_active, sort_order) 
             VALUES (?, ?, ?, ?, ?, ?, ?, 1, ?)
             ON DUPLICATE KEY UPDATE 
                name = VALUES(name), 
                name_tr = VALUES(name_tr), 
                name_en = VALUES(name_en),
                phone_code = VALUES(phone_code),
                sort_order = VALUES(sort_order)",
            [$country[0], $country[1], $country[2], $country[3], $country[4], $country[5], $country[6], $i + 1]
        );
        echo "✅ {$country[1]} ({$country[0]})\n";
    } catch (Exception $e) {
        echo "⚠️ {$country[0]}: " . $e->getMessage() . "\n";
    }
}

// users tablosuna country_id kolonu ekle
try {
    $db->query("ALTER TABLE users ADD COLUMN country_id INT NULL");
    echo "\n✅ country_id column added to users table\n";
} catch (Exception $e) {
    echo "\nℹ️ country_id column already exists in users\n";
}

echo "\n=== TOPLAM ÜLKELER ===\n";
$count = $db->query("SELECT COUNT(*) as c FROM countries")->fetch()['c'];
echo "Toplam: $count ülke\n";

echo "\n✅ Done!\n";
echo "</pre>";
